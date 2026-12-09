# Módulo "Apariencia Tahoe" de Preferencias del sistema (Plasma 6).
# Lo compila el hook 0030-kcm-apariencia.hook.chroot durante el build de la ISO.
cmake_minimum_required(VERSION 3.20)
project(kcm_linuxtahoe LANGUAGES CXX)
find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
find_package(Qt6 6.6 REQUIRED COMPONENTS Core Quick)
find_package(KF6 6.0 REQUIRED COMPONENTS KCMUtils CoreAddons)
kcmutils_add_qml_kcm(kcm_linuxtahoe SOURCES kcm_linuxtahoe.cpp)
target_link_libraries(kcm_linuxtahoe PRIVATE Qt6::Core Qt6::Quick KF6::KCMUtilsQuick KF6::CoreAddons)
