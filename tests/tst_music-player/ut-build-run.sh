#!/bin/bash
# SPDX-FileCopyrightText: 2026 UnionTech Software Technology Co., Ltd.
#
# SPDX-License-Identifier: GPL-3.0-or-later

#workdir=$(cd ../$(dirname $0)/deepin-movie/build-ut; pwd)
executable=tst_music-player #可执行程序的文件名

platform=`uname -m`
echo ${platform}

cd ./tests/tst_music-player/

mkdir -p html
mkdir -p report

echo " ===================CREAT LCOV REPROT==================== "
# CI 镜像 lcov 为 2.x：对 gcov 计数器与源码不一致（inconsistent/mismatch）
# 直接报错中断，任一阶段失败都会导致覆盖率无法产出。
# 因此每一步 lcov/genhtml 都需要带上 --ignore-errors
# （lcov 1.x 不支持 --ignore-errors，保持原行为）。
LCOV_MAJOR=$(lcov --version 2>/dev/null | grep -oE '[0-9]+(\.[0-9]+)+' | head -1 | cut -d. -f1)
LCOV_IGN=""
if [ "${LCOV_MAJOR:-0}" -ge 2 ]; then
    LCOV_IGN="--ignore-errors inconsistent,mismatch,unused"
fi

lcov $LCOV_IGN --directory ./CMakeFiles/tst_music-player.dir --zerocounters
ASAN_OPTIONS="fast_unwind_on_malloc=1" ./$executable
lcov $LCOV_IGN --directory . --capture --output-file ./html/${executable}_Coverage.info

echo " =================== do filter begin ==================== "

# 过滤：系统头、测试代码自身、构建产物（build-ut 目录含 autogen 生成的 moc/qrc）
lcov $LCOV_IGN --remove ./html/${executable}_Coverage.info \
    '*/usr/include/*' \
    '/usr/local/*' \
    '*/tests/*' \
    '*/build-ut/*' \
    '*/build*/*_autogen/*' \
    '*/moc_*.cpp' \
    '*/qrc_*.cpp' \
    -o ./html/${executable}_Coverage_fileter.info

echo " =================== do filter end ====================== "
    
genhtml $LCOV_IGN -o ./html ./html/${executable}_Coverage_fileter.info
    
mv ./html/index.html ./html/cov_${executable}.html
mv asan.log* asan_${executable}.log

cp -r ./html/ ../../
cp -r ./report/ ../../
cp ./asan_${executable}.log ../../

#ls report/

exit 0
