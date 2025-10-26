#!/bin/bash

# OpenResty C 代码检查工具安装脚本
# 适用于 macOS 系统

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== OpenResty C 代码检查工具安装脚本 ===${NC}"
echo ""

# 检查系统
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo -e "${RED}此脚本仅支持 macOS 系统${NC}"
    exit 1
fi

# 检查 Homebrew
check_homebrew() {
    if ! command -v brew >/dev/null 2>&1; then
        echo -e "${YELLOW}Homebrew 未安装，正在安装...${NC}"
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    else
        echo -e "${GREEN}✓ Homebrew 已安装${NC}"
    fi
}

# 安装 LLVM 工具链
install_llvm() {
    echo -e "${YELLOW}安装 LLVM 工具链...${NC}"
    
    # 尝试安装 LLVM
    if arch -arm64 brew install llvm 2>/dev/null || arch -x86_64 brew install llvm 2>/dev/null; then
        echo -e "${GREEN}✓ LLVM 安装成功${NC}"
        
        # 创建符号链接
        LLVM_PATH=$(brew --prefix llvm)
        if [ -d "$LLVM_PATH/bin" ]; then
            echo "LLVM 路径: $LLVM_PATH"
            echo "请将以下路径添加到您的 PATH 环境变量:"
            echo "export PATH=\"$LLVM_PATH/bin:\$PATH\""
        fi
    else
        echo -e "${YELLOW}⚠ LLVM 安装失败，将使用系统自带的 clang${NC}"
    fi
}

# 安装 cppcheck
install_cppcheck() {
    echo -e "${YELLOW}安装 cppcheck...${NC}"
    
    if arch -arm64 brew install cppcheck 2>/dev/null || arch -x86_64 brew install cppcheck 2>/dev/null; then
        echo -e "${GREEN}✓ cppcheck 安装成功${NC}"
    else
        echo -e "${YELLOW}⚠ cppcheck 安装失败，尝试从源码编译...${NC}"
        install_cppcheck_from_source
    fi
}

# 从源码安装 cppcheck
install_cppcheck_from_source() {
    echo -e "${YELLOW}从源码编译 cppcheck...${NC}"
    
    # 下载源码
    CPPCHECK_VERSION="2.13.4"
    CPPCHECK_URL="https://github.com/danmar/cppcheck/archive/${CPPCHECK_VERSION}.tar.gz"
    
    cd /tmp
    curl -L "$CPPCHECK_URL" -o cppcheck.tar.gz
    tar -xzf cppcheck.tar.gz
    cd "cppcheck-${CPPCHECK_VERSION}"
    
    # 编译安装
    make -j$(nproc)
    sudo make install
    
    echo -e "${GREEN}✓ cppcheck 从源码安装成功${NC}"
}

# 安装 ngx-releng（OpenResty 专用工具）
install_ngx_releng() {
    echo -e "${YELLOW}安装 ngx-releng...${NC}"
    
    # 检查是否已安装
    if command -v ngx-releng >/dev/null 2>&1; then
        echo -e "${GREEN}✓ ngx-releng 已安装${NC}"
        return
    fi
    
    # 下载并安装 ngx-releng
    NGX_RELENG_URL="https://raw.githubusercontent.com/openresty/openresty-devel-utils/master/ngx-releng"
    NGX_RELENG_PATH="/usr/local/bin/ngx-releng"
    
    if curl -L "$NGX_RELENG_URL" -o "$NGX_RELENG_PATH"; then
        chmod +x "$NGX_RELENG_PATH"
        echo -e "${GREEN}✓ ngx-releng 安装成功${NC}"
    else
        echo -e "${YELLOW}⚠ ngx-releng 安装失败${NC}"
    fi
}

# 配置环境变量
setup_environment() {
    echo -e "${YELLOW}配置环境变量...${NC}"
    
    SHELL_CONFIG=""
    if [ -f "$HOME/.zshrc" ]; then
        SHELL_CONFIG="$HOME/.zshrc"
    elif [ -f "$HOME/.bash_profile" ]; then
        SHELL_CONFIG="$HOME/.bash_profile"
    elif [ -f "$HOME/.bashrc" ]; then
        SHELL_CONFIG="$HOME/.bashrc"
    fi
    
    if [ -n "$SHELL_CONFIG" ]; then
        echo "" >> "$SHELL_CONFIG"
        echo "# OpenResty C 开发环境" >> "$SHELL_CONFIG"
        echo "export PATH=\"/usr/local/bin:\$PATH\"" >> "$SHELL_CONFIG"
        
        # 添加 LLVM 路径（如果存在）
        LLVM_PATH=$(brew --prefix llvm 2>/dev/null || echo "")
        if [ -n "$LLVM_PATH" ] && [ -d "$LLVM_PATH/bin" ]; then
            echo "export PATH=\"$LLVM_PATH/bin:\$PATH\"" >> "$SHELL_CONFIG"
        fi
        
        echo -e "${GREEN}✓ 环境变量已添加到 $SHELL_CONFIG${NC}"
        echo -e "${YELLOW}请运行 'source $SHELL_CONFIG' 或重新打开终端${NC}"
    else
        echo -e "${YELLOW}⚠ 未找到 shell 配置文件${NC}"
    fi
}

# 验证安装
verify_installation() {
    echo -e "${YELLOW}验证安装...${NC}"
    
    local all_ok=true
    
    # 检查 clang
    if command -v clang >/dev/null 2>&1; then
        echo -e "${GREEN}✓ clang: $(clang --version | head -1)${NC}"
    else
        echo -e "${RED}✗ clang 未找到${NC}"
        all_ok=false
    fi
    
    # 检查 clang-format
    if command -v clang-format >/dev/null 2>&1; then
        echo -e "${GREEN}✓ clang-format: $(clang-format --version)${NC}"
    else
        echo -e "${YELLOW}⚠ clang-format 未找到${NC}"
    fi
    
    # 检查 clang-tidy
    if command -v clang-tidy >/dev/null 2>&1; then
        echo -e "${GREEN}✓ clang-tidy: $(clang-tidy --version | head -1)${NC}"
    else
        echo -e "${YELLOW}⚠ clang-tidy 未找到${NC}"
    fi
    
    # 检查 cppcheck
    if command -v cppcheck >/dev/null 2>&1; then
        echo -e "${GREEN}✓ cppcheck: $(cppcheck --version)${NC}"
    else
        echo -e "${YELLOW}⚠ cppcheck 未找到${NC}"
    fi
    
    # 检查 ngx-releng
    if command -v ngx-releng >/dev/null 2>&1; then
        echo -e "${GREEN}✓ ngx-releng 已安装${NC}"
    else
        echo -e "${YELLOW}⚠ ngx-releng 未找到${NC}"
    fi
    
    if [ "$all_ok" = true ]; then
        echo -e "${GREEN}=== 安装完成！===${NC}"
    else
        echo -e "${YELLOW}=== 部分工具安装失败，请检查错误信息 ===${NC}"
    fi
}

# 主函数
main() {
    check_homebrew
    install_llvm
    install_cppcheck
    install_ngx_releng
    setup_environment
    verify_installation
    
    echo ""
    echo -e "${BLUE}使用说明:${NC}"
    echo "1. 运行 './scripts/code_check.sh check' 检查代码"
    echo "2. 运行 './scripts/code_check.sh fix' 修复格式"
    echo "3. 查看 .clang-format 和 .clang-tidy 配置文件"
}

# 运行主函数
main "$@"
