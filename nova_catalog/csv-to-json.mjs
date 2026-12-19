// csv-to-json.mjs — rebuild catalog.json from the two CSV files.
//
// Use it when you edit catalog.csv or categories.csv in Excel or Google Sheets.
// Fields the CSV does not carry (ratingCount, sold, order, createdAt, searchKeywords)
// are kept from the existing catalog.json, so keep that file next to the CSVs.
//
// Run:
//   node csv-to-json.mjs
//
// What the CSV controls: id, title, titleAr, categoryId, priceEGP, oldPriceEGP,
// imageCover, images (pipe separated), description, sizes (slash separated),
// colors (slash separated), variants ("S/white/4;M/black/2"), isActive.
// totalStock and rating in the CSV are ignored: stock is the sum of the variants
// and quantity is recalculated.

import { readFileSync, writeFileSync } from 'node:fs';

const COLORS = {
  white: '#f4f2ee', 'off-white': '#efe9dd', cream: '#efe6d5', black: '#141414',
  navy: '#1f2a44', beige: '#d9c9a8', 'light-blue': '#a8c6e0', olive: '#6b6b3a',
  grey: '#7a7a7a', charcoal: '#3a3a3a', brown: '#6b4a2f', red: '#a83232',
  green: '#2f5d3a', gold: '#c9a227', mint: '#b7dcc4', turquoise: '#2fa3a3',
  pink: '#e8b4c0', yellow: '#e8d06a', burgundy: '#6d1f2e', floral: '#b06a8a',
  indigo: '#2b3a67', blue: '#2f5f9e', camel: '#b98f5e',
};

function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  const src = text.replace(/^\uFEFF/, '');
  for (let i = 0; i < src.length; i += 1) {
    const ch = src[i];
    if (quoted) {
      if (ch === '"' && src[i + 1] === '"') { field += '"'; i += 1; }
      else if (ch === '"') quoted = false;
      else field += ch;
    } else if (ch === '"') quoted = true;
    else if (ch === ',') { row.push(field); field = ''; }
    else if (ch === '\n') { row.push(field); rows.push(row); row = []; field = ''; }
    else if (ch !== '\r') field += ch;
  }
  if (field.length || row.length) { row.push(field); rows.push(row); }
  const header = rows.shift().map((h) => h.trim());
  return rows.filter((r) => r.length > 1).map((r) =>
    Object.fromEntries(header.map((h, i) => [h, (r[i] ?? '').trim()])));
}

const toPiasters = (egp) => (egp === '' ? null : Math.round(Number(egp) * 100));

const existing = JSON.parse(readFileSync('./catalog.json', 'utf8'));
const previous = new Map(existing.products.map((p) => [p.id, p]));
const categoryNames = new Map(existing.categories.map((c) => [c.id, c]));

const catRows = parseCsv(readFileSync('./categories.csv', 'utf8'));
const categories = catRows.map((r) => ({
  id: r.id,
  name: r.name,
  nameAr: r.nameAr,
  imageUrl: r.imageUrl,
  order: Number(r.order),
  isActive: r.isActive.toLowerCase() !== 'false',
}));

const rows = parseCsv(readFileSync('./catalog.csv', 'utf8'));
const products = rows.map((r, index) => {
  const old = previous.get(r.id) ?? {};
  const cat = categoryNames.get(r.categoryId) ?? { name: r.categoryId, nameAr: r.categoryId };
  const sizes = r.sizes ? r.sizes.split('/').filter(Boolean) : [];
  const colors = r.colors ? r.colors.split('/').filter(Boolean) : [];
  const variants = r.variants
    ? r.variants.split(';').filter(Boolean).map((v) => {
        const [size, color, stock] = v.split('/');
        return {
          sku: `${r.id}-${size}-${color}`,
          size,
          color,
          colorHex: COLORS[color] ?? '#cccccc',
          stock: Number(stock || 0),
        };
      })
    : [];

  return {
    id: r.id,
    title: r.title,
    titleAr: r.titleAr,
    description: r.description,
    categoryId: r.categoryId,
    categoryName: cat.name,
    categoryNameAr: cat.nameAr,
    price: toPiasters(r.priceEGP),
    oldPrice: toPiasters(r.oldPriceEGP),
    imageCover: r.imageCover,
    images: r.images ? r.images.split('|').filter(Boolean) : [r.imageCover],
    sizes,
    colors,
    variantKeys: [...new Set(variants.map((v) => `${v.size}|${v.color}`))].sort(),
    variants,
    quantity: variants.reduce((sum, v) => sum + v.stock, 0),
    rating: Number(r.rating || old.rating || 4.5),
    ratingCount: old.ratingCount ?? 0,
    sold: old.sold ?? 0,
    isActive: r.isActive.toLowerCase() !== 'false',
    searchKeywords: old.searchKeywords ?? [r.title.toLowerCase(), r.titleAr],
    order: old.order ?? index + 1,
    createdAt: old.createdAt ?? new Date().toISOString(),
  };
});

writeFileSync('./catalog.json', JSON.stringify({ categories, products }, null, 2) + '\n', 'utf8');
console.log(`catalog.json rebuilt: ${categories.length} categories, ${products.length} products, ` +
  `${products.reduce((n, p) => n + p.variants.length, 0)} variants`);
