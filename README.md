# Universal Font Installer

**বাংলা-প্রথম। নিরাপত্তা-প্রথম। এক কমান্ডে ইনস্টল।**

[English README](README.en.md) · `v0.2.0` (pre-release) · Windows · Linux · macOS · লাইসেন্স: MIT

> ⚠️ **এটি একটি প্রি-রিলিজ।** তিনটি প্ল্যাটফর্মের ইনস্টলারই GitHub-এর আসল Windows, Linux ও macOS মেশিনে স্বয়ংক্রিয়ভাবে পরীক্ষিত। macOS এখনো আসল Mac-এ পরীক্ষা হয়নি।

## কেন এই প্রজেক্ট?

- AI দিয়ে বানানো বাংলা DOCX অন্য কম্পিউটারে খুললে ফন্টের অভাবে লেখা ভেঙে যায়।
- অফিস ডকুমেন্ট, পোস্টার বা প্রেজেন্টেশনের জন্য দরকারি বাংলা ফন্ট খুঁজে পাওয়া কঠিন।
- অজানা সাইট থেকে ফন্ট নামানো ঝুঁকিপূর্ণ।

এই টুল **যাচাইকৃত** ফন্ট, **অফিসিয়াল সোর্স** থেকে, **SHA-256 মিলিয়ে**, **অ্যাডমিন অধিকার ছাড়া** শুধু আপনার ইউজারের জন্য ইনস্টল করে।

## দ্রুত ইনস্টল (Windows)

PowerShell খুলে চালান:

```powershell
irm https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.ps1 | iex
```

### আরও নিরাপদ পদ্ধতি (সুপারিশকৃত): আগে ডাউনলোড, দেখে নিন, তারপর চালান

```powershell
irm https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.ps1 -OutFile install.ps1
notepad install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

একটি মেনু আসবে: বাংলা Unicode ফন্ট, ডিজাইন ফন্ট, ইংরেজি ফন্ট, সব সুপারিশকৃত ফন্ট, ইনস্টল-করা ফন্ট যাচাই, আপডেট ও আনইনস্টল।

### আনইনস্টল

মেনু থেকে **৮** বেছে নিন, অথবা `uninstall.ps1` চালান। এটি **শুধু এই টুলের ইনস্টল করা** ফন্ট সরায়, আপনার অন্য কোনো ফন্টে হাত দেয় না।

### Linux

```sh
curl -fsSL https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.sh | bash
```

### macOS

```sh
curl -fsSL https://raw.githubusercontent.com/Hasnat26/Universal-Font-Installer/v0.2.0/install.zsh | zsh
```

Linux ও macOS-এও একই মেনু আসে। কোনো sudo, Python বা Node.js লাগে না। বিস্তারিত: [docs/](docs/)।

## কোন ফন্ট আছে?

| ক্যাটাগরি | যাচাইকৃত ফন্ট |
|---|---|
| বাংলা Unicode | Noto Sans Bengali, Noto Serif Bengali, Hind Siliguri |
| বাংলা ডিজাইন | Anek Bangla, Baloo Da 2, Galada, Atma, Mina, Tiro Bangla |
| ইংরেজি | Inter, Roboto, Open Sans, Lato, Montserrat |
| Legacy (Bijoy/ANSI) | এখনো নেই: license যাচাই বাকি |

SolaimanLipi, Kalpurush, Siyam Rupali, Nikosh, SutonnyMJ ও আরও কিছু ফন্ট `pending-audit` অবস্থায় আছে। redistribution অধিকার নিশ্চিত না হওয়া পর্যন্ত এগুলো ডাউনলোড করা হয় না। বিস্তারিত: [`catalog/`](catalog/)।

## গুরুত্বপূর্ণ সীমাবদ্ধতা (সততার সঙ্গে)

- **ফন্ট ইনস্টল করলেই সব DOCX ঠিক হয় না।** ডকুমেন্টের encoding, embedded font ও Word-এর rendering-ও ভূমিকা রাখে।
- **Legacy/ANSI ফন্ট ইনস্টল করলে ANSI লেখা Unicode হয়ে যায় না।** ANSI → Unicode কনভার্সন এই টুলের স্কোপের বাইরে।
- Avro ও Bijoy হলো typing সফটওয়্যার, ফন্ট নয়। এই টুল কোনো keyboard ইনস্টল করে না।
- Noto, Inter, Roboto ইত্যাদি **variable font**। Word সব ভ্যারিয়েন্ট না-ও দেখাতে পারে। Hind Siliguri ও Lato-র static ফাইল Word-এ বেশি নির্ভরযোগ্য।

## নিরাপত্তা

শুধু HTTPS · প্রতিটি ফাইলের SHA-256, সাইজ ও ফাইল-হেডার যাচাই · commit-pinned URL · ইউজার-লেভেল ইনস্টল · ব্যর্থ হলে rollback · কোনো টেলিমেট্রি নেই। বিস্তারিত: [SECURITY.md](SECURITY.md)।

## সহযোগিতা

নতুন ফন্ট প্রস্তাব, বাগ রিপোর্ট বা license যাচাইয়ে সাহায্য করুন: [CONTRIBUTING.md](CONTRIBUTING.md)। কোনো ফন্ট ক্যাটালগে ঢুকতে হলে তার **উৎস, license ও SHA-256 যাচাই** লাগবে। ৫০টি যাচাইকৃত ফন্ট ৫০০টি অযাচাইকৃতের চেয়ে ভালো।

## লাইসেন্স

ইনস্টলার কোড: [MIT](LICENSE)। ফন্টগুলো এই রিপোতে নেই। প্রতিটি ফন্ট তার নিজস্ব license-এ (বেশিরভাগ SIL OFL 1.1) আপস্ট্রিম থেকে নামানো হয়।
