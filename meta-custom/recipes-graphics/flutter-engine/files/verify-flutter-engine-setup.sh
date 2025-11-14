#!/bin/bash

# verify-flutter-engine-setup.sh - 验证Flutter Engine和Flutter Pi的配置

set -e

echo "===== 验证Flutter Engine和Flutter Pi配置 ====="

# 检查必要的文件是否存在
check_files() {
    echo "\n检查Flutter Engine文件..."
    local flutter_engine_files=( 
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-engine/flutter-engine.inc"
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-engine/flutter-engine_git.bb"
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-engine/README.md"
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-engine/files/build-flutter-engine.sh"
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-engine/files/flutter-engine.env"
    )
    
    local missing_files=0
    for file in "${flutter_engine_files[@]}"; do
        if [ -f "$file" ]; then
            echo "✅ 找到: $file"
        else
            echo "❌ 缺少: $file"
            missing_files=$((missing_files + 1))
        fi
    done
    
    echo "\n检查Flutter Pi集成文件..."
    local flutter_pi_files=( 
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-pi/flutter-pi.inc"
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-pi/flutter-pi_git.bb"
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-pi/files/flutter-pi.service"
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-pi/files/flutter-engine-integration.patch"
    )
    
    for file in "${flutter_pi_files[@]}"; do
        if [ -f "$file" ]; then
            echo "✅ 找到: $file"
        else
            echo "❌ 缺少: $file"
            missing_files=$((missing_files + 1))
        fi
    done
    
    return $missing_files
}

# 检查脚本权限
check_permissions() {
    echo "\n检查脚本权限..."
    local script_files=( 
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-engine/files/build-flutter-engine.sh"
        "/home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-engine/files/flutter-engine.env"
    )
    
    local permission_issues=0
    for file in "${script_files[@]}"; do
        if [ -x "$file" ]; then
            echo "✅ 可执行: $file"
        else
            echo "⚠️  非可执行: $file (将修复)"
            chmod +x "$file" && echo "✅ 已修复权限"
        fi
    done
    
    return $permission_issues
}

# 验证依赖关系配置
verify_dependencies() {
    echo "\n验证依赖关系配置..."
    
    # 检查flutter-pi是否依赖flutter-engine
    if grep -q "flutter-engine" /home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-pi/flutter-pi.inc; then
        echo "✅ flutter-pi已正确依赖flutter-engine"
    else
        echo "❌ flutter-pi缺少flutter-engine依赖"
        return 1
    fi
    
    # 检查是否有正确的链接配置
    if grep -q "FLUTTER_ENGINE_PATH" /home/ccjian/yeti-yak/yeti-yak-sdk/meta-custom/recipes-graphics/flutter-pi/flutter-pi.inc; then
        echo "✅ 找到FLUTTER_ENGINE_PATH配置"
    else
        echo "❌ 缺少FLUTTER_ENGINE_PATH配置"
        return 1
    fi
    
    return 0
}

# 主函数
main() {
    echo "开始验证..."
    
    check_files
    local files_status=$?
    
    check_permissions
    local permissions_status=$?
    
    verify_dependencies
    local dependencies_status=$?
    
    echo "\n===== 验证结果 ====="
    if [ $files_status -eq 0 ] && [ $permissions_status -eq 0 ] && [ $dependencies_status -eq 0 ]; then
        echo "✅ 所有检查通过！配置看起来正确。"
        echo "\n接下来可以运行 bitbake flutter-engine flutter-pi 来构建组件。"
        return 0
    else
        echo "❌ 发现一些问题，请检查上面的输出。"
        
        if [ $files_status -ne 0 ]; then
            echo "   - 缺少 $files_status 个文件"
        fi
        
        if [ $permissions_status -ne 0 ]; then
            echo "   - 存在 $permissions_status 个权限问题"
        fi
        
        if [ $dependencies_status -ne 0 ]; then
            echo "   - 依赖配置有问题"
        fi
        
        return 1
    fi
}

# 运行主函数
main