# Frontend Demo

This is only a demo of a React frontend for Simpress JSON mode. It is not intended for production use.

## Build

Set `mode: json` in `config.yaml`, then run the following in the repository root.

```bash
./simpress build
npm install
npm run build
```

The output is written to `public/`. Run `npm run build` again after every `./simpress build`, which cleans `public/`.
