#include <iostream>
#include <type_traits>

// 演示static_assert的使用
// static_assert用于编译时断言检查

// 示例1：检查整数类型
template<typename T>
void checkIntegerType() {
    static_assert(
        std::is_integral<T>::value, "T must be an integral type");
    std::cout << "T is an integral type" << std::endl;
}

// 示例2：检查指针类型
template<typename T>
void checkPointerType() {
    static_assert(
        std::is_pointer<T>::value, "T must be a pointer type");
    std::cout << "T is a pointer type" << std::endl;
}

// 示例3：检查默认可构造类型
template<typename T>
void checkDefaultConstructible() {
    static_assert(
        std::is_default_constructible<T>::value, "T must be default constructible");
    std::cout << "T is default constructible" << std::endl;
}

// 示例4：条件性static_assert
template<typename T>
void conditionalCheck() {
    if constexpr (std::is_integral_v<T>) {
        static_assert(std::is_integral_v<T>, "Should be integral");
        std::cout << "T is integral" << std::endl;
    } else if constexpr (std::is_pointer_v<T>) {
        static_assert(std::is_pointer_v<T>, "Should be pointer");
        std::cout << "T is pointer" << std::endl;
    } else {
        static_assert(std::is_default_constructible_v<T>, "Should be default constructible");
        std::cout << "T is default constructible" << std::endl;
    }
}

// 示例5：自定义类型检查
emplate<typename T>
void customTypeCheck() {
    static_assert(
        std::is_integral_v<T> || std::is_pointer_v<T> || std::is_default_constructible_v<T>,
        "T must be either integral, pointer, or default constructible");
    std::cout << "T passed custom type check" << std::endl;
}

int main() {
    std::cout << "=== static_assert 示例 ===" << std::endl;
    
    // 测试整数类型
    std::cout << "\n1. 测试整数类型:" << std::endl;
    checkIntegerType<int>();
    checkIntegerType<char>();
    // checkIntegerType<double>(); // 这行会编译失败
    
    // 测试指针类型
    std::cout << "\n2. 测试指针类型:" << std::endl;
    checkPointerType<int*>();
    checkPointerType<char*>();
    // checkPointerType<int>(); // 这行会编译失败
    
    // 测试默认可构造类型
    std::cout << "\n3. 测试默认可构造类型:" << std::endl;
    checkDefaultConstructible<int>();
    checkDefaultConstructible<std::string>();
    
    // 测试条件性检查
    std::cout << "\n4. 测试条件性检查:" << std::endl;
    conditionalCheck<int>();
    conditionalCheck<int*>();
    conditionalCheck<std::string>();
    
    // 测试自定义类型检查
    std::cout << "\n5. 测试自定义类型检查:" << std::endl;
    customTypeCheck<int>();
    customTypeCheck<int*>();
    customTypeCheck<std::string>();
    
    return 0;
}