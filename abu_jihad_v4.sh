#!/data/data/com.termux/files/usr/bin/bash
# ============================================================
#   أبو جهاد v4.0 — القالوسغلي
# ============================================================

RED='\033[1;31m'; GREEN='\033[1;32m'; YELLOW='\033[1;33m'
BLUE='\033[1;34m'; CYAN='\033[1;36m'; MAGENTA='\033[1;35m'
WHITE='\033[1;37m'; BOLD='\033[1m'; NC='\033[0m'

BASE_DIR="$HOME/abu_jihad_results"
mkdir -p "$BASE_DIR"

show_splash() {
    clear
    echo -e "${CYAN}"
    echo "  ╔══════════════════════════════════════════════════════════╗"
    echo "  ║   █████╗ ██████╗ ██╗   ██╗    ██╗██╗██╗  ██╗ █████╗ ██████╗ "
    echo "  ║  ██╔══██╗██╔══██╗██║   ██║    ██║██║██║  ██║██╔══██╗██╔══██╗"
    echo "  ║  ███████║██████╔╝██║   ██║    ██║██║███████║███████║██║  ██║"
    echo "  ║  ██╔══██║██╔══██╗██║   ██║██   ██║██║██╔══██║██╔══██║██║  ██║"
    echo "  ║  ██║  ██║██████╔╝╚██████╔╝╚█████╔╝██║██║  ██║██║  ██║██████╔╝"
    echo "  ║  ╚═╝  ╚═╝╚═════╝  ╚═════╝  ╚════╝ ╚═╝╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝ "
    echo "  ║          🌟 القالوسغلي — أبو جهاد 🌟                     ║"
    echo "  ╚══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    sleep 1.5
}

show_header() {
    clear
    echo -e "${MAGENTA}${BOLD}"
    echo "  ╔══════════════════════════════════════════════════════════╗"
    echo "  ║  🎯  أبو جهاد v4.0 — القالوسغلي  🎯                     ║"
    echo "  ║  🌐  Web PT Suite — من الاستطلاع إلى التقرير             ║"
    echo "  ╚══════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

check_tools() {
    local missing=()
    for t in nmap nuclei whois dig curl openssl ffuf subfinder httpx whatweb sqlmap nikto wpscan; do
        command -v "$t" >/dev/null 2>&1 || missing+=("$t")
    done
    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${YELLOW}⚠️  أدوات ناقصة:${NC} ${RED}${missing[*]}${NC}"
        echo -e "${YELLOW}💡 شغّل الخيار [40] لتثبيتها${NC}"
        sleep 2
    else
        echo -e "${GREEN}✅ جميع الأدوات مثبتة${NC}"
        sleep 1
    fi
}

setup_dir() {
    local target="$1"
    local clean=$(echo "$target" | sed 's|https\?://||;s|/.*||;s|:.*||')
    RESULT_DIR="$BASE_DIR/$clean/$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$RESULT_DIR"/{recon,discovery,scanning,manual,reports}
}

ask_target() {
    echo -e "${YELLOW}📌 أدخل الهدف (URL / IP / نطاق):${NC}"
    echo -n "   ➜ "
    read TARGET
    if [ -z "$TARGET" ]; then
        echo -e "${RED}❌ لم تدخل هدفاً!${NC}"
        sleep 2
        return 1
    fi
    if [[ ! "$TARGET" =~ ^https?:// ]] && [[ "$TARGET" =~ \. ]]; then
        TARGET="https://$TARGET"
    fi
    setup_dir "$TARGET"
    echo -e "${GREEN}✅ الهدف: $TARGET${NC}"
    echo -e "${GREEN}📁 النتائج: $RESULT_DIR${NC}"
    sleep 1
    return 0
}

run_tool() {
    local tool_name="$1"; local command="$2"; local sub_dir="$3"; local detect_msg="$4"
    local output_file="$RESULT_DIR/$sub_dir/${tool_name// /_}_$(date +%H%M%S).txt"
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${CYAN}🔍 جاري التحقيق...${NC} ${WHITE}$tool_name${NC}"
    echo -e "${YELLOW}📡 ${detect_msg}${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    eval "$command" 2>&1 | tee "$output_file"
    echo ""
    echo -e "${GREEN}✅ انتهى: $tool_name${NC}"
    echo -e "${CYAN}📁 النتائج: $output_file${NC}"
    echo -n "اضغط Enter للعودة..."; read
}

show_menu() {
    show_header
    echo -e "${BOLD}📋 اختر الأداة يا أبو جهاد:${NC}"
    echo ""
    echo -e "${MAGENTA}━━━ [1] الاستطلاع (Recon) ━━━${NC}"
    echo -e "${CYAN}  [1]${NC}  WHOIS 🕵️    [2]${NC} DIG 🌐    [3]${NC} Subfinder 🔎"
    echo -e "${CYAN}  [4]${NC}  HTTPX 📡    [5]${NC} WhatWeb 🔬  [6]${NC} CURL 📋"
    echo ""
    echo -e "${MAGENTA}━━━ [2] اكتشاف المحتوى (Discovery) ━━━${NC}"
    echo -e "${CYAN}  [7]${NC}  FFUF أدلة 📂   [8]${NC} FFUF ملفات 📄   [9]${NC} Dirsearch 🗂️"
    echo ""
    echo -e "${MAGENTA}━━━ [3] الفحص الآلي (Scanning) ━━━${NC}"
    echo -e "${CYAN} [10]${NC} Nmap سريع ⚡  [11]${NC} Nmap خدمات 🔍  [12]${NC} Nmap كامل 💥"
    echo -e "${CYAN} [13]${NC} Nuclei حرج 🚨  [14]${NC} Nuclei عالي ⚠️   [15]${NC} Nuclei شامل 🔬"
    echo -e "${CYAN} [16]${NC} Nuclei WP 📰  [17]${NC} Nuclei CVE 🎯  [18]${NC} Nuclei SSL 🔐"
    echo -e "${CYAN} [19]${NC} Nikto 🛡️      [20]${NC} WPScan 📰"
    echo ""
    echo -e "${MAGENTA}━━━ [4] الاختبار اليدوي (Manual) ━━━${NC}"
    echo -e "${CYAN} [21]${NC} SQLmap 💉  [22]${NC} XSS 🧪  [23]${NC} Headers 📋  [24]${NC} SSL 🔐"
    echo ""
    echo -e "${MAGENTA}━━━ [5] سير عمل كامل ━━━${NC}"
    echo -e "${CYAN} [25]${NC} 🚀 كامل (6 مراحل)  [26]${NC} ⚡ سريع (3)  [27]${NC} 📰 WordPress"
    echo ""
    echo -e "${YELLOW}━━━ [6] إداري ━━━${NC}"
    echo -e "${YELLOW} [30]${NC} 📂 النتائج  [31]${NC} 📋 الإصدارات  [32]${NC} 🔄 تحديث  [33]${NC} 🩺 صحة"
    echo -e "${YELLOW} [40]${NC} 📦 تثبيت  [41]${NC} 📖 دليل"
    echo ""
    echo -e "${RED}  [0]${NC}  🚪 خروج"
    echo -n "اختر رقم: "
}

handle_choice() {
    case "$1" in
        1) ask_target || return; run_tool "whois" "whois $(echo $TARGET | sed 's|https\?://||;s|/.*||')" "recon" "جاري التحقيق في ملكية النطاق..." ;;
        2) ask_target || return; run_tool "dig" "dig $(echo $TARGET | sed 's|https\?://||;s|/.*||') ANY +noall +answer" "recon" "جاري البحث في سجلات DNS..." ;;
        3) ask_target || return; local d=$(echo "$TARGET" | sed 's|https\?://||;s|/.*||;s|:.*||'); run_tool "subfinder" "subfinder -d $d -silent" "recon" "جاري البحث عن نطاقات فرعية..." ;;
        4) ask_target || return; run_tool "httpx" "httpx -u $TARGET -status-code -title -tech-detect -silent" "recon" "جاري فحص النطاقات الحية..." ;;
        5) ask_target || return; run_tool "whatweb" "whatweb $TARGET" "recon" "جاري كشف التقنيات..." ;;
        6) ask_target || return; run_tool "curl" "curl -sI $TARGET" "recon" "جاري قراءة رؤوس HTTP..." ;;
        7) ask_target || return; echo -n "wordlist: "; read WL; [ ! -f "$WL" ] && echo "غير موجود" && sleep 2 && return; run_tool "ffuf_dirs" "ffuf -u $TARGET/FUZZ -w $WL -mc 200,204,301,302,307,401,403 -t 10" "discovery" "جاري البحث عن أدلة..." ;;
        8) ask_target || return; echo -n "wordlist: "; read WL; [ ! -f "$WL" ] && echo "غير موجود" && sleep 2 && return; run_tool "ffuf_files" "ffuf -u $TARGET/FUZZ -w $WL -mc 200,204,301,302,307,401,403 -e .php,.html,.js,.txt,.zip,.bak -t 10" "discovery" "جاري البحث عن ملفات..." ;;
        9) ask_target || return; run_tool "dirsearch" "dirsearch -u $TARGET -e php,html,js,txt,zip,bak -t 10" "discovery" "جاري البحث عن مسارات..." ;;
        10) ask_target || return; local h=$(echo "$TARGET" | sed 's|https\?://||;s|/.*||;s|:.*||'); run_tool "nmap_fast" "nmap -F -T4 $h" "scanning" "جاري فحص المنافذ..." ;;
        11) ask_target || return; local h=$(echo "$TARGET" | sed 's|https\?://||;s|/.*||;s|:.*||'); run_tool "nmap_services" "nmap -sV -T4 $h" "scanning" "جاري كشف الخدمات..." ;;
        12) ask_target || return; local h=$(echo "$TARGET" | sed 's|https\?://||;s|/.*||;s|:.*||'); run_tool "nmap_full" "nmap -A -T4 $h" "scanning" "جاري الفحص الكامل..." ;;
        13) ask_target || return; run_tool "nuclei_critical" "nuclei -u $TARGET -s critical -rate-limit 10 -stats" "scanning" "جاري البحث عن ثغرات حرجة..." ;;
        14) ask_target || return; run_tool "nuclei_high" "nuclei -u $TARGET -s critical,high -rate-limit 10 -stats" "scanning" "جاري التحقيق في الثغرات..." ;;
        15) ask_target || return; run_tool "nuclei_medium" "nuclei -u $TARGET -s critical,high,medium -rate-limit 10 -stats" "scanning" "جاري التحقيق الشامل..." ;;
        16) ask_target || return; run_tool "nuclei_wordpress" "nuclei -u $TARGET -tags wordpress,cve,wp-plugin -rate-limit 10 -stats" "scanning" "جاري البحث في WordPress..." ;;
        17) ask_target || return; run_tool "nuclei_cve" "nuclei -u $TARGET -tags cve -rate-limit 10 -stats" "scanning" "جاري البحث في CVE..." ;;
        18) ask_target || return; run_tool "nuclei_ssl" "nuclei -u $TARGET -tags ssl,tls -rate-limit 10 -stats" "scanning" "جاري التحقيق في SSL..." ;;
        19) ask_target || return; run_tool "nikto" "nikto -h $TARGET" "scanning" "جاري فحص خادم الويب..." ;;
        20) ask_target || return; run_tool "wpscan" "wpscan --url $TARGET --enumerate u,vp,vt 2>/dev/null" "scanning" "جاري فحص WordPress..." ;;
        21) ask_target || return; echo -n "URL كامل مع معاملات: "; read FURL; run_tool "sqlmap" "sqlmap -u \"$FURL\" --batch --level=1 --risk=1" "manual" "جاري التحقيق في SQLi..." ;;
        22) ask_target || return; local x="$RESULT_DIR/manual/xss_payloads_$(date +%H%M%S).txt"; printf '%s\n' '# XSS Payloads' '<script>alert(1)</script>' '<img src=x onerror=alert(1)>' '<svg onload=alert(1)>' '<body onload=alert(1)>' '<input autofocus onfocus=alert(1)>' '<details open ontoggle=alert(1)>' 'javascript:alert(1)' > "$x"; echo -e "${GREEN}✅ $x${NC}"; cat "$x"; echo -n "Enter..."; read ;;
        23) ask_target || return; run_tool "security_headers" "curl -sI $TARGET" "manual" "جاري فحص رؤوس الأمان..." ;;
        24) ask_target || return; local d=$(echo "$TARGET" | sed 's|https\?://||;s|/.*||;s|:.*||'); run_tool "ssl_cert" "echo | openssl s_client -connect $d:443 -servername $d 2>/dev/null | openssl x509 -noout -text" "manual" "جاري قراءة شهادة SSL..." ;;
        25) ask_target || return; local h=$(echo "$TARGET" | sed 's|https\?://||;s|/.*||;s|:.*||'); echo -e "${MAGENTA}🚀 سير العمل الكامل${NC}"; whois "$h" 2>/dev/null | head -30 | tee "$RESULT_DIR/reports/01_whois.txt"; dig "$h" ANY +noall +answer 2>/dev/null | tee "$RESULT_DIR/reports/02_dns.txt"; nmap -sV -T4 "$h" 2>&1 | tee "$RESULT_DIR/reports/03_nmap.txt"; whatweb "$TARGET" 2>/dev/null | tee "$RESULT_DIR/reports/04_whatweb.txt"; nuclei -u "$TARGET" -s critical,high,medium -rate-limit 10 -stats 2>&1 | tee "$RESULT_DIR/reports/05_nuclei.txt"; curl -sI "$TARGET" 2>&1 | tee "$RESULT_DIR/reports/06_headers.txt"; echo -e "${GREEN}✅ $RESULT_DIR/reports/${NC}"; echo -n "Enter..."; read ;;
        26) ask_target || return; local h=$(echo "$TARGET" | sed 's|https\?://||;s|/.*||;s|:.*||'); nmap -F -T4 "$h" 2>&1 | tee "$RESULT_DIR/reports/01_nmap.txt"; nuclei -u "$TARGET" -s critical,high -rate-limit 10 -stats 2>&1 | tee "$RESULT_DIR/reports/02_nuclei.txt"; curl -sI "$TARGET" 2>&1 | tee "$RESULT_DIR/reports/03_headers.txt"; echo -e "${GREEN}✅ ${NC}"; echo -n "Enter..."; read ;;
        27) ask_target || return; local h=$(echo "$TARGET" | sed 's|https\?://||;s|/.*||;s|:.*||'); nmap -sV -p 80,443 "$h" 2>&1 | tee "$RESULT_DIR/reports/01_nmap.txt"; nuclei -u "$TARGET" -tags wordpress,cve -rate-limit 10 -stats 2>&1 | tee "$RESULT_DIR/reports/02_nuclei.txt"; wpscan --url "$TARGET" --enumerate u,vp 2>/dev/null | tee "$RESULT_DIR/reports/03_wpscan.txt"; curl -sI "$TARGET/readme.html" 2>&1 | tee "$RESULT_DIR/reports/04_readme.txt"; echo -e "${GREEN}✅ ${NC}"; echo -n "Enter..."; read ;;
        30) echo -e "${BLUE}📁 النتائج:${NC}"; find "$BASE_DIR" -maxdepth 2 -type d 2>/dev/null | head -30; echo -n "مسار ملف (أو Enter): "; read F; [ -n "$F" ] && [ -f "$F" ] && cat "$F"; echo -n "Enter..."; read ;;
        31) for t in nmap nuclei whois dig curl openssl ffuf subfinder httpx whatweb sqlmap nikto wpscan; do command -v "$t" >/dev/null 2>&1 && echo -e "${GREEN}✅${NC} $t" || echo -e "${RED}❌${NC} $t"; done; echo -n "Enter..."; read ;;
        32) run_tool "update_templates" "nuclei -ut" "reports" "جاري تحديث القوالب..." ;;
        33) nuclei -hc 2>&1; echo -n "Enter..."; read ;;
        40) echo -e "${BLUE}📦 تثبيت...${NC}"; pkg install nmap whois dnsutils curl openssl git golang -y; go install github.com/ffuf/ffuf/v2@latest 2>/dev/null; go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest 2>/dev/null; go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest 2>/dev/null; pip install dirsearch 2>/dev/null; echo -e "${GREEN}✅ تم${NC}"; echo -n "Enter..."; read ;;
        41) clear; echo -e "${CYAN}📖 دليل أبو جهاد v4.0${NC}"; echo ""; echo "المرحلة 1: الاستطلاع [1-6]"; echo "المرحلة 2: الاكتشاف [7-9]"; echo "المرحلة 3: الفحص [10-20]"; echo "المرحلة 4: اليدوي [21-24]"; echo "المرحلة 5: سير عمل [25-27]"; echo "إداري [30-41]"; echo ""; echo "⚠️ استخدم فقط على مواقعك"; echo -n "Enter..."; read ;;
        0) echo -e "${GREEN}👋 إلى اللقاء يا أبو جهاد!${NC}"; exit 0 ;;
        *) echo -e "${RED}❌ اختيار غير صحيح!${NC}"; sleep 1 ;;
    esac
}

show_splash
check_tools
while true; do
    show_menu
    read CHOICE
    handle_choice "$CHOICE"
done
