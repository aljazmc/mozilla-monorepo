/** Lints this project with the recommended rules. */
export default {
    ignore: [
        ".cache",
        ".git",
        ".yarn",
        "coverage",
        "dist",
        "node_modules",
        "types",
        "yarn.lock",
        "*.tsbuildinfo",
    ],
    rules: {
        includes: ["**", "!**/dist", "!**/types", "!**/*.js", "!coverage"],
        preset: "recommended",
    },
};
