const dayjs = require("dayjs");
console.log("PixelHorizons Git DEV - v1");
console.log("Node.js :", process.version);
console.log("Dayjs :", dayjs().format("YYYY-MM-DD HH:mm:ss"));
setInterval(() => console.log("Serveur opérationnel"), 10000);
process.on("SIGINT", () => { console.log("Arrêt propre du serveur"); process.exit(0); });
