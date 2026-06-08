package com.example.irasasales_flutter

import android.os.Build
import java.io.File

/**
 * Native root detection utility.
 *
 * Checks for root indicators including:
 * - su binary in known system paths
 * - busybox binary presence
 * - Root management app packages
 * - Root cloaking app packages
 * - Dangerous system properties (ro.debuggable=1, ro.secure=0)
 * - test-keys in build tags
 * - System partition write access
 *
 * Returns true if ANY indicator is found, false if device appears clean.
 * Defaults to true (rooted) if detection encounters an error (fail-safe).
 */
object RootChecker {

    /** Known paths where su binary may be located */
    private val SU_PATHS = arrayOf(
        "/system/bin/su",
        "/system/xbin/su",
        "/sbin/su",
        "/system/su",
        "/system/bin/.ext/.su",
        "/system/usr/we-need-root/su-backup",
        "/system/xbin/mu",
        "/data/local/su",
        "/data/local/bin/su",
        "/data/local/xbin/su",
        "/cache/su",
        "/dev/su"
    )

    /** Known paths where busybox binary may be located */
    private val BUSYBOX_PATHS = arrayOf(
        "/system/bin/busybox",
        "/system/xbin/busybox",
        "/sbin/busybox",
        "/data/local/bin/busybox",
        "/data/local/xbin/busybox"
    )

    /** Package names of root management apps */
    private val ROOT_MANAGEMENT_APPS = arrayOf(
        "com.noshufou.android.su",
        "com.noshufou.android.su.elite",
        "eu.chainfire.supersu",
        "com.koushikdutta.superuser",
        "com.thirdparty.superuser",
        "com.yellowes.su",
        "com.topjohnwu.magisk",
        "me.phh.superuser",
        "com.kingroot.kinguser",
        "com.kingo.root",
        "com.smedialink.onecleanpro",
        "com.zhiqupk.root.global"
    )

    /** Package names of root cloaking apps */
    private val ROOT_CLOAKING_APPS = arrayOf(
        "com.devadvance.rootcloak",
        "com.devadvance.rootcloakplus",
        "de.robv.android.xposed.installer",
        "com.saurik.substrate",
        "com.zachspong.temprootremovejb",
        "com.amphoras.hidemyroot",
        "com.amphoras.hidemyrootadfree",
        "com.formyhm.hiderootPremium",
        "com.formyhm.hideroot"
    )

    /**
     * Performs all root detection checks.
     * Returns true if device appears rooted, false otherwise.
     * Defaults to true on any error (fail-safe).
     */
    fun isDeviceRooted(): Boolean {
        return try {
            checkSuBinary() ||
            checkBusybox() ||
            checkRootManagementApps() ||
            checkCloakingApps() ||
            checkDangerousProperties() ||
            checkTestKeys() ||
            checkSystemPartitionWriteAccess()
        } catch (e: Exception) {
            // Fail-safe: assume rooted on any error
            true
        }
    }

    /** Checks if su binary exists in known paths */
    private fun checkSuBinary(): Boolean {
        return SU_PATHS.any { path ->
            try {
                File(path).exists()
            } catch (e: Exception) {
                false
            }
        }
    }

    /** Checks if busybox binary exists in known paths */
    private fun checkBusybox(): Boolean {
        return BUSYBOX_PATHS.any { path ->
            try {
                File(path).exists()
            } catch (e: Exception) {
                false
            }
        }
    }

    /** Checks if any known root management apps are installed */
    private fun checkRootManagementApps(): Boolean {
        return ROOT_MANAGEMENT_APPS.any { pkg ->
            try {
                File("/data/data/$pkg").exists()
            } catch (e: Exception) {
                false
            }
        }
    }

    /** Checks if any known root cloaking apps are installed */
    private fun checkCloakingApps(): Boolean {
        return ROOT_CLOAKING_APPS.any { pkg ->
            try {
                File("/data/data/$pkg").exists()
            } catch (e: Exception) {
                false
            }
        }
    }

    /**
     * Checks for dangerous system properties:
     * - ro.debuggable=1 (device is debuggable)
     * - ro.secure=0 (adb runs as root)
     */
    private fun checkDangerousProperties(): Boolean {
        return try {
            val process = Runtime.getRuntime().exec("getprop")
            val output = process.inputStream.bufferedReader().readText()
            process.waitFor()

            val isDebuggable = output.contains("[ro.debuggable]: [1]")
            val isInsecure = output.contains("[ro.secure]: [0]")

            isDebuggable || isInsecure
        } catch (e: Exception) {
            false
        }
    }

    /**
     * Checks if build tags contain "test-keys" which indicates
     * the ROM was signed with test keys (typically custom ROMs).
     */
    private fun checkTestKeys(): Boolean {
        return try {
            val buildTags = Build.TAGS
            buildTags != null && buildTags.contains("test-keys")
        } catch (e: Exception) {
            false
        }
    }

    /**
     * Checks if the /system partition is mounted as writable.
     * A writable system partition is a strong indicator of root.
     */
    private fun checkSystemPartitionWriteAccess(): Boolean {
        return try {
            val process = Runtime.getRuntime().exec("mount")
            val output = process.inputStream.bufferedReader().readText()
            process.waitFor()

            // Look for /system mounted with rw (read-write) flag
            output.lines().any { line ->
                line.contains("/system") && line.contains(" rw")
            }
        } catch (e: Exception) {
            false
        }
    }
}
