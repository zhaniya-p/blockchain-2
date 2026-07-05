const tokenAddress = "0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0"; // ERC-20
const nftAddress   = "0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9"; // ERC-721

const tokenAbi = [
  "function name() view returns (string)",
  "function symbol() view returns (string)",
  "function decimals() view returns (uint8)",
  "function balanceOf(address) view returns (uint256)",
  "function transfer(address to, uint256 amount) returns (bool)"
];

const nftAbi = [
  "function balanceOf(address owner) view returns (uint256)",
  "function tokenOfOwnerByIndex(address owner, uint256 index) view returns (uint256)",
  "function tokenURI(uint256 tokenId) view returns (string)",
  "function mintNFT(address to, string uri)"
];

let provider, signer, tokenContract, nftContract;
let tokenDecimals = 18;

function setTx(hash) {
  document.getElementById("tx").innerText = hash || "-";
}

function requireConnected() {
  if (!signer || !tokenContract || !nftContract) {
    throw new Error("Not connected. Click Connect MetaMask first.");
  }
}

async function connect() {
  try {
    if (!window.ethereum) return alert("Install MetaMask!");

    await window.ethereum.request({ method: "eth_requestAccounts" });

    provider = new ethers.BrowserProvider(window.ethereum);
    signer = await provider.getSigner();

    const net = await provider.getNetwork();
    document.getElementById("net").innerText = net.chainId.toString();

    const addr = await signer.getAddress();
    document.getElementById("wallet").innerText = addr;

    tokenContract = new ethers.Contract(tokenAddress, tokenAbi, signer);
    nftContract   = new ethers.Contract(nftAddress, nftAbi, signer);

    await updateTokenInfo();
    await updateBalance();
    await updateNFTList();

  } catch (e) {
    console.error(e);
    alert(e.message || "Connect failed");
  }
}

async function updateTokenInfo() {
  requireConnected();
  const name = await tokenContract.name();
  const symbol = await tokenContract.symbol();
  tokenDecimals = Number(await tokenContract.decimals());

  document.getElementById("token-info").innerText = `${name} (${symbol})`;
}

async function updateBalance() {
  requireConnected();
  const addr = await signer.getAddress();
  const balRaw = await tokenContract.balanceOf(addr);

  document.getElementById("erc20-balance-raw").innerText = balRaw.toString();
  document.getElementById("erc20-balance-human").innerText =
    ethers.formatUnits(balRaw, tokenDecimals);
}

async function sendToken() {
  try {
    requireConnected();

    const to = document.getElementById("erc20-recipient").value.trim();
    const amountStr = document.getElementById("erc20-amount").value.trim();

    if (!to || !amountStr) return alert("Fill recipient + amount");
    if (!ethers.isAddress(to)) return alert("Invalid recipient address");

    const amount = ethers.parseUnits(amountStr, tokenDecimals);

    const tx = await tokenContract.transfer(to, amount);
    setTx(tx.hash);

    await tx.wait();
    await updateBalance();
  } catch (e) {
    console.error(e);
    alert(e.shortMessage || e.message || "Transfer failed");
  }
}

async function mintNFT() {
  try {
    requireConnected();

    const to = document.getElementById("nft-recipient").value.trim();
    const uri = document.getElementById("nft-tokenuri").value.trim();

    if (!to || !uri) return alert("Fill recipient + tokenURI");
    if (!ethers.isAddress(to)) return alert("Invalid recipient address");

    const tx = await nftContract.mintNFT(to, uri);
    setTx(tx.hash);

    await tx.wait();
    await updateNFTList();
  } catch (e) {
    console.error(e);
    alert(e.shortMessage || e.message || "Mint failed");
  }
}

async function updateNFTList() {
  requireConnected();

  const addr = await signer.getAddress();
  const bal = await nftContract.balanceOf(addr);

  const list = document.getElementById("nft-list");
  list.innerHTML = "";

  for (let i = 0; i < Number(bal); i++) {
    const tokenId = await nftContract.tokenOfOwnerByIndex(addr, BigInt(i));
    const uri = await nftContract.tokenURI(tokenId);

    const li = document.createElement("li");
    li.innerText = `Token #${tokenId.toString()} → ${uri}`;
    list.appendChild(li);
  }

  if (Number(bal) === 0) {
    const li = document.createElement("li");
    li.innerText = "(No NFTs yet — mint one!)";
    list.appendChild(li);
  }
}

document.getElementById("connect").onclick = connect;
document.getElementById("send-token").onclick = sendToken;
document.getElementById("mint-nft").onclick = mintNFT;
