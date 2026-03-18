# GitHub 部署与使用指南

## 📤 上传到GitHub

### 步骤1：准备文件

确保以下文件已准备好：
- ✅ 所有源代码（backend/, ml-service/, frontend-vue/, frontend/, database/）
- ✅ install.bat - 自动安装环境
- ✅ start.bat - 启动服务
- ✅ .gitignore - 排除大文件
- ✅ README.md - 项目说明

### 步骤2：上传到GitHub

**方法一：使用脚本（推荐）**

双击运行：
```
一键上传到GitHub.bat
```

按提示完成上传。

**方法二：手动命令行**

```bash
cd d:\zdw_project

# 初始化仓库
git init

# 添加远程仓库（替换为你的仓库地址）
git remote add origin https://github.com/link-light/zdw.git

# 添加所有文件
git add .

# 提交
git commit -m "Initial commit"

# 推送
git push -u origin master
```

---

## 📥 在新环境使用

### 步骤1：克隆仓库

```bash
git clone https://github.com/link-light/zdw.git
cd zdw
```

### 步骤2：启动系统

**Windows用户：**
```bash
install.bat
```

这会自动：
1. 下载 Python 3.11
2. 下载 Node.js 18
3. 安装所有依赖
4. 启动所有服务
5. 打开浏览器

---

## 🌿 Git分支管理建议

### 创建开发分支
```bash
# 创建并切换到dev分支
git checkout -b dev

# 开发完成后合并到主分支
git checkout master
git merge dev
```

### 提交规范
```bash
# 功能开发
git commit -m "feat: 添加降雨预测功能"

# Bug修复
git commit -m "fix: 修复输入框遮挡问题"

# 文档更新
git commit -m "docs: 更新部署说明"
```

---

## 🔒 注意事项

### 不要上传的文件（已在.gitignore中）
- ❌ python311/ - Python环境（太大）
- ❌ nodejs/ - Node.js环境（太大）
- ❌ node_modules/ - npm依赖
- ❌ __pycache__/ - Python缓存
- ❌ *.zip - 压缩包

### 可以上传的文件
- ✅ 所有源代码（.py, .vue, .js, .java）
- ✅ 配置文件（.json, .yml, .xml）
- ✅ 启动脚本（.bat, .sh）
- ✅ 文档（.md, .txt）
- ✅ 数据库脚本（.sql）

---

## 🚀 快速命令参考

### 日常开发
```bash
# 查看状态
git status

# 添加修改
git add .

# 提交
git commit -m "修改说明"

# 推送
git push

# 拉取更新
git pull
```

### 版本回退
```bash
# 查看历史
git log --oneline

# 回退到某个版本
git reset --hard <commit_id>

# 强制推送（谨慎使用）
git push -f
```

---

## 💡 提示

1. **首次上传可能较慢**，因为Git需要处理所有文件
2. **后续更新很快**，只上传修改的文件
3. **大文件不要传**，让新环境自动下载
4. **定期提交代码**，避免丢失修改

---

## 📞 常见问题

### Q: git push 提示没有权限？
A: 确保你是仓库的所有者，或有写入权限

### Q: 上传后文件太大？
A: 检查.gitignore是否正确配置，确保python311/和nodejs/没有被上传

### Q: 克隆后无法启动？
A: 确保运行了 install.bat，让它自动下载环境

---

**现在可以运行 `一键上传到GitHub.bat` 上传了！**
