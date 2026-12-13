# site/ —— 线上站点的全部文件

这个目录就是 `https://www.dingding6.xyz/` 的内容，改完用根目录的 `deploy.ps1` 发布。

**完整的结构说明、样式分区、加文章步骤、已知技术债，都写在根目录的
[`README.md`](../代码框架_维护手册.md) 里**，从那里看起。

本地预览：

```powershell
cd site
python -m http.server 8080   # 然后打开 http://localhost:8080
```

或者直接双击 `index.html`（路径都是相对的，`file://` 也能正常跑）。
