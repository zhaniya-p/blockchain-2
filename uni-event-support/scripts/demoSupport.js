const hre = require("hardhat");

async function main() {
  const platformAddr = "0xE313A3d5941231d2F82edE93b32797236058634A";

  const platform = await hre.ethers.getContractAt("EventSupport", platformAddr);
  const [signer] = await hre.ethers.getSigners();
  const me = await signer.getAddress();

  console.log("Me:", me);

  // 1) Create a fresh event (1 hour)
  const txC = await platform.createEvent("DEMO EVENT", hre.ethers.parseEther("0.05"), 3600);
  console.log("create tx:", txC.hash);
  const rcC = await txC.wait();
  console.log("create mined, status:", rcC.status);

  // 2) Pin the EXACT id we just created
  const id = await platform.eventCount();
  console.log("Pinned eventId:", id.toString());

  // Sanity check: show title + deadline + now
  const e0 = await platform.eventsData(id);
  console.log("Title:", e0[1]);
  console.log("Deadline:", e0[3].toString());
  console.log("Now:", Math.floor(Date.now() / 1000).toString());

  // 3) Support THIS pinned id
  const txS = await platform.supportEvent(id, { value: hre.ethers.parseEther("0.01") });
  console.log("support tx:", txS.hash);
  let rcS = null;

// попробуем до 60 раз (≈ 2 минуты при 2 сек интервале)
for (let i = 0; i < 60; i++) {
  rcS = await hre.ethers.provider.getTransactionReceipt(txS.hash);
  if (rcS) break;
  await new Promise((r) => setTimeout(r, 2000));
}

if (!rcS) {
  console.log("Support tx is still pending. Hash:", txS.hash);
  return;
}

console.log("support mined, status:", rcS.status, "block:", rcS.blockNumber);

  // 4) Verify onchain value
  const onchainTx = await hre.ethers.provider.getTransaction(txS.hash);
  console.log("tx.value:", onchainTx.value.toString());

  // 5) Read updated state
  const e1 = await platform.eventsData(id);
  console.log("totalSupportedWei:", e1[4].toString());
  console.log("mySupport:", (await platform.supportOf(id, me)).toString());
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
