# C++ 编译环境部署指南

## 环境信息
- **操作系统**: macOS 24.1.0
- **编译器**: Apple Clang 16.0.0
- **构建工具**: Make, CMake 3.31.3
- **C++标准**: C++17

## 项目结构
```
C_Plus_course/
├── hello_world.cpp          # 示例C++程序
├── Makefile                 # Make构建配置
├── CMakeLists.txt          # CMake构建配置
├── .vscode/                # VS Code配置
│   ├── tasks.json          # 构建任务配置
│   ├── launch.json         # 调试配置
│   └── c_cpp_properties.json # C++智能感知配置
├── build/                  # CMake构建目录
└── README.md              # 本文件
```

## 使用方法

### 1. 使用Make编译
```bash
# 编译程序
make

# 编译并运行
make run

# 编译调试版本
make debug

# 清理编译文件
make clean

# 查看帮助
make help
```

### 2. 使用CMake编译
```bash
# 配置项目
cmake -B build -S . -DCMAKE_BUILD_TYPE=Debug

# 编译项目
cmake --build build

# 运行程序
./build/bin/hello_world
```

### 3. 使用VS Code
1. 打开VS Code
2. 安装C/C++扩展
3. 使用快捷键：
   - `Cmd+Shift+P` → "Tasks: Run Task" → 选择构建任务
   - `F5` 开始调试
   - `Cmd+Shift+B` 快速构建

## 编译选项说明
- `-std=c++17`: 使用C++17标准
- `-Wall -Wextra`: 启用所有警告
- `-O2`: 优化级别2
- `-g`: 生成调试信息
- `-DDEBUG`: 定义DEBUG宏

## 验证环境
运行以下命令验证环境是否正确配置：
```bash
# 检查编译器版本
g++ --version
clang++ --version

# 编译并运行测试程序
make run
```

## 下一步
现在您可以开始编写C++程序了！建议从以下方面开始：
1. 学习C++基础语法
2. 了解STL标准库
3. 学习面向对象编程
4. 掌握现代C++特性（C++11/14/17/20）
