+++
title = "Hello World，Hexo 与功能摘抄"
date = 2019-11-29T12:00:00+08:00
categories = ["博客", "Hexo"]
tags = ["博客", "工具配置"]
images = ['cover.webp']
+++

> [!NOTE] 起点记录
>
> 这是最早从 CSDN 迁移到独立静态博客（Hexo + GitHub Pages）时的第一篇纪念文章与常用命令备忘，现已一并归档至本站。

## Hello，World~

总感觉原来用CSDN写博客太多人看到了，现在开始使用Hexo+GitHub托管的方式写博客。会加很多碎碎念~~

新心情，新头像，Hello World！

![](https://huhong12345.github.io/2019/11/29/Hello%20World%EF%BC%8CHexo/a.jpg)

---

## Hexo 部分功能摘抄

### 先放几个有用的博客：

[https://zhuanlan.zhihu.com/p/26625249](https://zhuanlan.zhihu.com/p/26625249)

[https://tengj.github.io/categories/hexo%E5%B9%B2%E8%B4%A7%E7%B3%BB%E5%88%97/](https://tengj.github.io/categories/hexo%E5%B9%B2%E8%B4%A7%E7%B3%BB%E5%88%97/)

[https://tengj.github.io/2016/03/06/hexo4/](https://tengj.github.io/2016/03/06/hexo4/)

### 常用的Hexo 命令

```py
npm install hexo -g #安装Hexo
npm update hexo -g #升级
hexo init #初始化博客

简写命令
hexo n "我的博客" == hexo new "我的博客" #新建文章
hexo g == hexo generate #生成
hexo s == hexo server #启动服务预览
hexo d == hexo deploy #部署

hexo server #Hexo会监视文件变动并自动更新，无须重启服务器
hexo server -s #静态模式
hexo server -p 5000 #更改端口
hexo server -i 192.168.1.1 #自定义 IP
hexo clean #清除缓存，若是网页正常情况下可以忽略这条命令
```

这三个命令依次为新建一篇博客文章、生成网页、在本地预览的操作。
