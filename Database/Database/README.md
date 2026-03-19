# Firestore database import

1. Put your Firebase **service account JSON** in this folder as `config.json`.
2. Ensure `database.json` is present (the Firestore export to import).
3. In this folder run:
   ```bash
   npm install
   node import
   ```

This imports all collections from `database.json` into your Firestore project (the one in `config.json`).
