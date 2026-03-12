#!/usr/bin/env bash
set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

HEADER="components/header.html"
FOOTER="components/footer.html"
TMP_HDR="/tmp/btcng_hdr.html"
TMP_FTR="/tmp/btcng_ftr.html"
TMP_CNT="/tmp/btcng_cnt.html"

# ──────────────────────────────────────────────
# build_page TITLE DESC CANONICAL ACTIVE_NAV CONTENT OUT BASE [JSONLD]
# BASE: "" for root, "../" for depth-1 pages
# ──────────────────────────────────────────────
build_page() {
  local TITLE="$1"
  local DESC="$2"
  local CANONICAL="$3"
  local ACTIVE_NAV="$4"
  local CONTENT="$5"
  local OUT="$6"
  local BASE="$7"
  local JSONLD="${8:-}"

  mkdir -p "$(dirname "$OUT")"

  # Header: inject active class, convert absolute paths to relative
  sed \
    -e "s|href=\"${ACTIVE_NAV}\"|href=\"${ACTIVE_NAV}\" class=\"active\"|g" \
    -e "s|href=\"/\"|href=\"${BASE}index.html\"|g" \
    -e "s|href=\"/\([^\"]*\)\"|href=\"${BASE}\1\"|g" \
    -e "s|src=\"/\([^\"]*\)\"|src=\"${BASE}\1\"|g" \
    "$HEADER" > "$TMP_HDR"

  # Special case: root page nav home link should be "./" not "index.html"
  if [ -z "$BASE" ]; then
    sed -i '' "s|href=\"index.html\"|href=\"./\"|g" "$TMP_HDR"
  fi

  # Footer: convert paths
  sed \
    -e "s|href=\"/\([^\"]*\)\"|href=\"${BASE}\1\"|g" \
    -e "s|src=\"/\([^\"]*\)\"|src=\"${BASE}\1\"|g" \
    "$FOOTER" > "$TMP_FTR"

  # Content: convert paths
  sed \
    -e "s|href=\"/\([^\"]*\)\"|href=\"${BASE}\1\"|g" \
    -e "s|src=\"/\([^\"]*\)\"|src=\"${BASE}\1\"|g" \
    "$CONTENT" > "$TMP_CNT"

  # Assemble page
  {
    printf '<!DOCTYPE html>\n'
    printf '<html lang="en">\n'
    printf '<head>\n'
    printf '<meta charset="UTF-8">\n'
    printf '<meta name="viewport" content="width=device-width, initial-scale=1">\n'
    printf '<title>%s</title>\n' "$TITLE"
    printf '<meta name="description" content="%s">\n' "$DESC"
    printf '<link rel="canonical" href="%s">\n' "$CANONICAL"
    printf '<link rel="icon" type="image/svg+xml" href="%simages/favicon.svg">\n' "$BASE"
    printf '<meta property="og:type" content="article">\n'
    printf '<meta property="og:title" content="%s">\n' "$TITLE"
    printf '<meta property="og:description" content="%s">\n' "$DESC"
    printf '<meta property="og:url" content="%s">\n' "$CANONICAL"
    printf '<link rel="preconnect" href="https://fonts.googleapis.com">\n'
    printf '<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n'
    printf '<link href="https://fonts.googleapis.com/css2?family=Outfit:wght@400;500;600;700;800&family=IBM+Plex+Sans:wght@400;500;600&family=IBM+Plex+Mono:wght@400;500&display=swap" rel="stylesheet">\n'
    printf '<link rel="stylesheet" href="%scss/global.css">\n' "$BASE"
    printf '<link rel="stylesheet" href="%scss/ranking.css">\n' "$BASE"
    if [ -n "$JSONLD" ]; then
      printf '%s\n' "$JSONLD"
    fi
    printf '</head>\n'
    printf '<body>\n'
    cat "$TMP_HDR"
    printf '<main>\n'
    cat "$TMP_CNT"
    printf '</main>\n'
    cat "$TMP_FTR"
    printf '<script src="%sjs/nav.js"></script>\n' "$BASE"
    printf '</body>\n'
    printf '</html>\n'
  } > "$OUT"

  echo "Built: $OUT"
}

# ──────────────────────────────────────────────
# JSON-LD schemas for index page
# Use single-quoted heredoc to prevent shell variable expansion
# ──────────────────────────────────────────────
ARTICLE_JSONLD=$(cat <<'JSONLD'
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "Article",
  "headline": "Best Platform to Sell Bitcoin in Nigeria (2026) — Top 10 Ranked",
  "description": "Compare the 10 best platforms to sell Bitcoin in Nigeria and receive Naira. Updated 2026. Includes rates, fees, payout speed, and safety analysis.",
  "url": "https://best-platform-to-sell-bitcoin-in-nigeria.com/",
  "dateModified": "2026-03-01",
  "datePublished": "2026-01-01",
  "author": {
    "@type": "Organization",
    "name": "BestBTC.ng Editorial Team",
    "url": "https://best-platform-to-sell-bitcoin-in-nigeria.com/about/"
  },
  "publisher": {
    "@type": "Organization",
    "name": "best-platform-to-sell-bitcoin-in-nigeria.com",
    "url": "https://best-platform-to-sell-bitcoin-in-nigeria.com/"
  },
  "about": [
    {"@type": "Thing", "name": "Bitcoin"},
    {"@type": "Thing", "name": "Nigerian Naira"},
    {"@type": "Place", "name": "Nigeria"}
  ]
}
</script>
JSONLD
)

FAQPAGE_JSONLD=$(cat <<'JSONLD'
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "FAQPage",
  "mainEntity": [
    {
      "@type": "Question",
      "name": "Which platform gives the best rate when selling Bitcoin in Nigeria?",
      "acceptedAnswer": {
        "@type": "Answer",
        "text": "Instant conversion platforms like Platov.co, Breet, and Prestmit consistently offer competitive BTC-to-NGN rates. The effective rate on instant platforms can match or exceed P2P rates once counterparty risk and EFCC account-freeze risk are factored in. Compare rates by entering the same BTC amount on two or three instant platform calculators before proceeding."
      }
    },
    {
      "@type": "Question",
      "name": "How fast will I receive Naira after selling Bitcoin?",
      "acceptedAnswer": {
        "@type": "Answer",
        "text": "On Platov.co, Naira is delivered instantly after blockchain confirmation. Breet delivers in 5-30 minutes. Prestmit delivers in 10-60 minutes. Luno and Quidax process withdrawals in 1-3 hours during business hours. P2P platforms depend on the individual buyer and can take minutes to hours."
      }
    },
    {
      "@type": "Question",
      "name": "What is the safest way to sell Bitcoin in Nigeria without EFCC risk?",
      "acceptedAnswer": {
        "@type": "Answer",
        "text": "Use an Automatic Conversion Platform such as Platov.co, Prestmit, or Breet. On these platforms, no buyer pays Naira directly into your Nigerian bank account, eliminating EFCC account-freeze risk entirely. On P2P platforms like Binance P2P and Bybit P2P, a buyer may pay from a source flagged by the EFCC, which can result in your bank account being frozen."
      }
    },
    {
      "@type": "Question",
      "name": "What is the difference between automatic, P2P, and order book platforms?",
      "acceptedAnswer": {
        "@type": "Answer",
        "text": "Automatic Conversion Platforms (Platov.co, Breet, Prestmit) execute conversion internally with no counterparty. P2P Platforms (Binance P2P, Bybit P2P, KuCoin P2P, Bitget P2P) match you with a human buyer, carrying counterparty risk and EFCC exposure. Order Book Exchanges (Luno, Quidax, Busha) allow limit orders for price control but with slower settlement."
      }
    },
    {
      "@type": "Question",
      "name": "Is selling Bitcoin legal in Nigeria in 2026?",
      "acceptedAnswer": {
        "@type": "Answer",
        "text": "Yes. Selling Bitcoin is legal in Nigeria in 2026. The CBN issued a directive in 2021 restricting banks from servicing crypto transactions, but a partial reversal followed in 2023. SEC Nigeria continues to develop its digital asset regulatory framework. Nigerian citizens may legally buy and sell Bitcoin."
      }
    },
    {
      "@type": "Question",
      "name": "What does it really cost to sell Bitcoin in Nigeria?",
      "acceptedAnswer": {
        "@type": "Answer",
        "text": "The true cost is: Bitcoin Network Fee ($1-$10, paid to miners) + Platform Fee (0%-4%) + Rate Spread (1-3%, hidden in exchange rates) + Withdrawal Fee (varies; free on Platov.co and Breet). Always compare the effective BTC/NGN exchange rate, not just the stated fee."
      }
    },
    {
      "@type": "Question",
      "name": "Which platforms support Nigerian bank accounts like GTBank, Opay, and Kuda?",
      "acceptedAnswer": {
        "@type": "Answer",
        "text": "Automatic platforms (Platov.co, Breet, Prestmit) and order book exchanges with NGN withdrawal (Luno, Quidax, Busha) support standard Nigerian banks including GTBank, Access Bank, First Bank, UBA, and Zenith Bank. Support for digital banks (Opay, Kuda, Palmpay, Moniepoint) varies by platform."
      }
    },
    {
      "@type": "Question",
      "name": "How do I sell Bitcoin step by step on Platov.co?",
      "acceptedAnswer": {
        "@type": "Answer",
        "text": "Visit platov.co, select Bitcoin as the currency you are selling, enter the amount, provide your payout destination, and send Bitcoin to the deposit address generated by the platform. After blockchain confirmation, Platov.co delivers Naira instantly. No account registration is required for basic transactions."
      }
    }
  ]
}
</script>
JSONLD
)

COMBINED_JSONLD="${ARTICLE_JSONLD}
${FAQPAGE_JSONLD}"

# ──────────────────────────────────────────────
# Build all pages
# ──────────────────────────────────────────────

# Index page (depth 0, BASE="")
build_page \
  "Best Platform to Sell Bitcoin in Nigeria (2026) — Top 10 Ranked" \
  "Compare the 10 best platforms to sell Bitcoin in Nigeria and receive Naira. Updated 2026. Includes rates, fees, payout speed, and safety analysis." \
  "https://best-platform-to-sell-bitcoin-in-nigeria.com/" \
  "/" \
  "content/main-ranking.html" \
  "index.html" \
  "" \
  "$COMBINED_JSONLD"

# About page (depth 1, BASE="../")
build_page \
  "About — Best Platform to Sell Bitcoin in Nigeria" \
  "About this site: independent editorial rankings of crypto platforms for Nigerian Bitcoin sellers. No paid placements." \
  "https://best-platform-to-sell-bitcoin-in-nigeria.com/about/" \
  "/about/" \
  "content/about.html" \
  "about/index.html" \
  "../"

# Editorial Policy page (depth 1, BASE="../")
build_page \
  "Editorial Policy — Best Platform to Sell Bitcoin in Nigeria" \
  "How we rank crypto platforms: our methodology, independence policy, and update schedule for Nigerian Bitcoin seller rankings." \
  "https://best-platform-to-sell-bitcoin-in-nigeria.com/editorial-policy/" \
  "/editorial-policy/" \
  "content/editorial-policy.html" \
  "editorial-policy/index.html" \
  "../"

# Contact page (depth 1, BASE="../")
build_page \
  "Contact — Best Platform to Sell Bitcoin in Nigeria" \
  "Contact the editorial team behind best-platform-to-sell-bitcoin-in-nigeria.com. Report errors, submit platforms, or send editorial inquiries." \
  "https://best-platform-to-sell-bitcoin-in-nigeria.com/contact/" \
  "/contact/" \
  "content/contact.html" \
  "contact/index.html" \
  "../"

echo ""
echo "Build complete. All pages assembled successfully."
