# nosync.sh

让 `node_modules` / `.git` 等目录快速设置为 macOS iCloud Drive 不同步。

该脚本会为目标目录及其所有子目录写入扩展属性：
`com.apple.fileprovider.ignore#P`，从而让 iCloud Drive 跳过同步。

---

## ✨ 功能特点

- **零参数**：在当前目录递归查找 `node_modules` 和 `.git` 并处理
- **可选参数**：传入目录名或路径，只处理指定目标
- **安全输出**：每个目标仅输出一条汇总结果
- **去重处理**：避免重复标记同一目录

---

## 📦 适用环境

- macOS
- 需要 `xattr` 命令（系统自带）
- 目标目录需位于 iCloud Drive 管理的路径下才有效

---

## 🚀 使用方式

先在当前终端加载函数：

```bash
source ./nosync.sh
```

### 1) 不带参数：自动处理当前目录下的 `node_modules` 和 `.git`

```bash
nosync
```

### 2) 传入目录名：递归查找并处理该目录名

```bash
nosync node_modules
nosync .git
```

### 3) 传入具体路径：直接处理该目录

```bash
nosync /path/to/project/node_modules
```

---

## ✅ 输出示例

```
ok: ./node_modules  (dirs: 1280, ok: 1280)
already: ./project/.git  (dirs: 45, ok: 45)
fail: ./big_dir  (dirs: 2000, ok: 1999, fail: 1)
```

含义说明：

- `ok`：全部目录成功写入
- `already`：根目录已有标记（仍会对子目录补齐）
- `fail`：有部分目录写入失败

---

## 🔍 常见问题

**Q: 为什么仍然在同步？**  
A: 仅当目录处于 iCloud Drive 管理路径下时该标记才生效。

**Q: 能否撤销？**  
A: 可以手动清除扩展属性，例如：

```bash
xattr -d com.apple.fileprovider.ignore#P /path/to/dir
```

---

## 📄 许可

按需添加许可证信息（MIT / Apache-2.0 等）。

---

## 🙏 致谢

本项目灵感来自以下仓库（感谢原作者分享）：

```text
https://github.com/haochuan9421/nosync-icloud/tree/master
```

---

如有问题或改进建议，欢迎提 Issue！
