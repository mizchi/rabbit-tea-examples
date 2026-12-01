# Rabbit Tea examples

Clone the repository with its pinned Rabbit Tea source.

```sh
git clone --recurse-submodules https://github.com/mizchi/rabbit-tea-examples.git
cd rabbit-tea-examples
moon update
cd counter
npm ci
npm run dev
```

Run `npm run build` in an example directory to build its production assets.
In an existing checkout, initialize the submodule with
`git submodule update --init`. Every example resolves the pinned source through
its MoonBit workspace.
