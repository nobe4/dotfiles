pragma Singleton

import Quickshell

Singleton {
    // Format bytes value to 4 characters, including the unit multiplier, e.g. "1.0K", " 23M", "  1G".
    function formatBytes(value) {
        const units = "KMGTP";
        let unit = -1;

        while (value >= 999.5 && unit < units.length - 1) {
            value /= 1024;
            unit++;
        }

        const amount = (value < 9.95 ? value.toFixed(1) : value.toFixed(0)) + ( unit >= 0 ? units[unit] : "");

        return amount.padStart(4, " ");
    }
}
