#!/bin/bash
export QT_QPA_PLATFORM='offscreen'
QTEST_FUNCTION_TIMEOUT='800000'
rm -rf ${HOME}/.cache/deepin/deepin-music/*
rm -rf ${HOME}/.config/deepin/deepin-music/*

export builddir=build-ut
export reportdir=build-ut
export scriptdir="$(cd "$(dirname "$0")" && pwd)"
export projectdir="$(cd "${scriptdir}/.." && pwd)"

# 项目根目录和构建目录
PROJECT_ROOT="${projectdir}"
BUILD_DIR="${projectdir}/${builddir}"
TESTS_DIR="${scriptdir}"

# 清理并创建构建目录
rm -rf "${BUILD_DIR}"
mkdir -p "${BUILD_DIR}"

# 使用 -S -B 参数明确指定源码和构建目录
# 依赖自举：流水线 pbuilder 安装可能被节点中断打断（dpkg 锁未释放），
# 回退逐个安装也拿不到锁，导致部分构建依赖缺失（#568：cmake 因缺
# qt6-5compat-dev 失败）。运行期还需 vlc-plugin-base（libvlc 插件）。
# UT 容器为 root，缺则自动补装（已装则跳过）。
UT_BUILD_DEPS="qt6-5compat-dev libicu-dev libmpris-qt6-dev libsdl1.2debian libsdl2-dev libtag1-dev libvlc-dev libvlccore-dev libxtst-dev"
UT_RUNTIME_DEPS="vlc-plugin-base"
_ut_missing=""
for _p in ${UT_BUILD_DEPS} ${UT_RUNTIME_DEPS}; do
    dpkg -s "$_p" >/dev/null 2>&1 || _ut_missing="$_ut_missing $_p"
done
if [ -n "$_ut_missing" ]; then
    echo ">>> installing missing deps:$_ut_missing"
    apt-get update -qq && apt-get install -y -qq ${_ut_missing} \
        || { echo "ERROR: failed to install:$_ut_missing" >&2; exit 1; }
fi

cmake -DCMAKE_BUILD_TYPE=Debug -DENABLE_UT=ON -S "${PROJECT_ROOT}" -B "${BUILD_DIR}"
make -j8 -C "${BUILD_DIR}"

# 运行 libdmusic-test
cd "${BUILD_DIR}/tests/libdmusic-test"
set +e
bash "${TESTS_DIR}/libdmusic-test/ut-build-run.sh"
test_exit_code=$?
set -e

# 生成摘要 JSON
echo "==> Generating summary JSON: ${projectdir}/${reportdir}/ut-summary.json"

export GTEST_XML_DIR="${TESTS_DIR}/libdmusic-test/report"
export COVERAGE_INFO="${TESTS_DIR}/libdmusic-test/html/libdmusic-test_Coverage_fileter.info"
python3 "${scriptdir}/gen-ut-summary.py"

exit $test_exit_code
