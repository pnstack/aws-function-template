#!/usr/bin/env node
/* eslint-disable @typescript-eslint/no-var-requires */
"use strict";

const fs = require("fs");
const path = require("path");

const rootDir = path.resolve(__dirname, "..");
const functionsDir = path.join(rootDir, "functions");
const infraDir = path.join(rootDir, "infra");
const outputPath = path.join(infraDir, "functions.auto.tfvars.json");

function readJson(filePath) {
  return JSON.parse(fs.readFileSync(filePath, "utf8"));
}

function getFunctionDirs() {
  if (!fs.existsSync(functionsDir)) {
    return [];
  }
  return fs
    .readdirSync(functionsDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name);
}

function normalizeFunctionConfig(name, config) {
  const routes =
    Array.isArray(config.routes) && config.routes.length > 0
      ? config.routes
      : [`ANY /${name}`, `ANY /${name}/{proxy+}`];

  return {
    lambda_zip_path: `../dist/${name}.zip`,
    runtime: config.runtime,
    handler: config.handler,
    architecture: config.architecture || "arm64",
    timeout: typeof config.timeout === "number" ? config.timeout : 10,
    memory_size:
      typeof config.memory_size === "number" ? config.memory_size : 128,
    env_vars: config.env_vars || {},
    routes,
  };
}

function buildFunctionsMap() {
  const functionsMap = {};
  for (const name of getFunctionDirs()) {
    const configPath = path.join(functionsDir, name, "function.json");
    if (!fs.existsSync(configPath)) {
      continue;
    }
    const config = readJson(configPath);
    functionsMap[name] = normalizeFunctionConfig(name, config);
  }
  return functionsMap;
}

const output = { functions: buildFunctionsMap() };
fs.writeFileSync(outputPath, JSON.stringify(output, null, 2) + "\n");
console.log(`Wrote ${path.relative(rootDir, outputPath)}`);
