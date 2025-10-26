#!/bin/bash

# OpenResty C 代码检查脚本
# 基于 OpenResty C 编码风格指南
# https://openresty.org/cn/c-coding-style-guide.html

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 项目根目录
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

# 检查的文件类型
C_FILES=$(find . -name "*.c" -o -name "*.cpp" -o -name "*.h" -o -name "*.hpp" | grep -v build/ | grep -v .git/)

echo -e "${BLUE}=== OpenResty C 代码检查工具 ===${NC}"
echo -e "${BLUE}项目目录: $PROJECT_ROOT${NC}"
echo ""

# 函数：检查 clang-format
check_clang_format() {
    echo -e "${YELLOW}1. 检查代码格式化...${NC}"
    
    if command -v clang-format >/dev/null 2>&1; then
        echo "使用 clang-format 检查代码格式..."
        for file in $C_FILES; do
            if [ -f "$file" ]; then
                echo "检查文件: $file"
                if ! clang-format --dry-run --Werror "$file" >/dev/null 2>&1; then
                    echo -e "${RED}格式错误: $file${NC}"
                    clang-format --dry-run "$file"
                    return 1
                fi
            fi
        done
        echo -e "${GREEN}✓ 代码格式检查通过${NC}"
    else
        echo -e "${YELLOW}⚠ clang-format 未安装，跳过格式检查${NC}"
    fi
    echo ""
}

# 函数：检查 clang-tidy
check_clang_tidy() {
    echo -e "${YELLOW}2. 检查代码质量...${NC}"
    
    if command -v clang-tidy >/dev/null 2>&1; then
        echo "使用 clang-tidy 检查代码质量..."
        for file in $C_FILES; do
            if [ -f "$file" ]; then
                echo "检查文件: $file"
                clang-tidy "$file" -- -std=c++17 -I. 2>/dev/null || true
            fi
        done
        echo -e "${GREEN}✓ 代码质量检查完成${NC}"
    else
        echo -e "${YELLOW}⚠ clang-tidy 未安装，跳过质量检查${NC}"
    fi
    echo ""
}

# 函数：OpenResty 特定检查
check_openresty_rules() {
    echo -e "${YELLOW}3. OpenResty 特定规则检查...${NC}"
    
    local errors=0
    
    for file in $C_FILES; do
        if [ -f "$file" ]; then
            echo "检查文件: $file"
            
            # 检查行尾空格
            if grep -l '[[:space:]]$' "$file" >/dev/null 2>&1; then
                echo -e "${RED}错误: $file 包含行尾空格${NC}"
                errors=$((errors + 1))
            fi
            
            # 检查制表符
            if grep -l $'\t' "$file" >/dev/null 2>&1; then
                echo -e "${RED}错误: $file 包含制表符，应使用4个空格${NC}"
                errors=$((errors + 1))
            fi
            
            # 检查行长度（80字符限制）
            if awk 'length($0) > 80 { print "行 " NR ": " $0 }' "$file" | head -5; then
                echo -e "${YELLOW}警告: $file 包含超过80字符的行${NC}"
            fi
            
            # 检查函数命名（camelBack风格）
            if grep -n '^[[:space:]]*[a-zA-Z_][a-zA-Z0-9_]*[[:space:]]*[a-zA-Z_][a-zA-Z0-9_]*[[:space:]]*(' "$file" | grep -v '^[[:space:]]*[a-z][a-zA-Z0-9]*[[:space:]]*('; then
                echo -e "${YELLOW}警告: $file 函数命名可能不符合camelBack风格${NC}"
            fi
            
            # 检查变量命名
            if grep -n '^[[:space:]]*[A-Z][a-zA-Z0-9_]*[[:space:]]*[a-zA-Z_][a-zA-Z0-9_]*' "$file" | grep -v '^[[:space:]]*[A-Z][A-Z_]*[[:space:]]*[a-zA-Z_][a-zA-Z0-9_]*'; then
                echo -e "${YELLOW}警告: $file 变量命名可能不符合camelBack风格${NC}"
            fi
        fi
    done
    
    if [ $errors -eq 0 ]; then
        echo -e "${GREEN}✓ OpenResty 规则检查通过${NC}"
    else
        echo -e "${RED}✗ 发现 $errors 个错误${NC}"
        return 1
    fi
    echo ""
}

# 函数：自动修复格式
fix_format() {
    echo -e "${YELLOW}4. 自动修复代码格式...${NC}"
    
    if command -v clang-format >/dev/null 2>&1; then
        for file in $C_FILES; do
            if [ -f "$file" ]; then
                echo "修复文件: $file"
                clang-format -i "$file"
            fi
        done
        echo -e "${GREEN}✓ 代码格式修复完成${NC}"
    else
        echo -e "${YELLOW}⚠ clang-format 未安装，跳过格式修复${NC}"
    fi
    echo ""
}

# 函数：显示帮助信息
show_help() {
    echo "OpenResty C 代码检查工具"
    echo ""
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo "  check     检查代码格式和质量（默认）"
    echo "  fix       自动修复代码格式"
    echo "  help      显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 check    # 检查代码"
    echo "  $0 fix      # 修复格式"
}

# 主函数
main() {
    case "${1:-check}" in
        "check")
            check_clang_format
            check_clang_tidy
            check_openresty_rules
            echo -e "${GREEN}=== 代码检查完成 ===${NC}"
            ;;
        "fix")
            fix_format
            echo -e "${GREEN}=== 格式修复完成 ===${NC}"
            ;;
        "help"|"-h"|"--help")
            show_help
            ;;
        *)
            echo -e "${RED}未知选项: $1${NC}"
            show_help
            exit 1
            ;;
    esac
}

# 运行主函数
main "$@"
