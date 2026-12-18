# dist/ — готовые сборки

Собранные программы **не хранятся в репозитории**: они публикуются в
[**Releases**](https://github.com/klimov-kn/TMC_Suite_Linux_GUI/releases).

Как собрать самому — в [`BUILD_ORDER.md`](../BUILD_ORDER.md), подробно — на сайте проекта
[www.tamic.ru](https://www.tamic.ru/docs/platforms/linux-gui.html#build). Результаты появятся здесь:

```
dist/
├── linux-x86-64/
│   ├── bin/    planarrt_h, planarrt_x, tmcgrout, tmcros, tmc_dn, fieldview, TplDesigner, gen_lr2
│   └── lib/    библиотеки пакета
├── tmc-suite_2.1.0_amd64.deb                установщик (собирает installer/package_linux.sh)
├── tmc-suite-2.1.0-linux-x86-64.tar.gz      архив
└── TMC_Suite-2.1.0-x86_64.AppImage          образ
```
