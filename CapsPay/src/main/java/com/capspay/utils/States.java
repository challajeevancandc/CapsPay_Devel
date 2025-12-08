package com.capspay.utils;

import java.util.HashMap;
import java.util.Map;

public enum States {

    // US States
    ALABAMA                         ("AL"),
    ALASKA                          ("AK"),
    AMERICAN_SAMOA                  ("AS"),
    ARIZONA                         ("AZ"),
    ARKANSAS                        ("AR"),
    CALIFORNIA                      ("CA"),
    COLORADO                        ("CO"),
    CONNECTICUT                     ("CT"),
    DELAWARE                        ("DE"),
    DISTRICT_OF_COLUMBIA            ("DC"),
    FEDERATED_STATES_OF_MICRONESIA  ("FM"),
    FLORIDA                         ("FL"),
    GEORGIA                         ("GA"),
    GUAM                            ("GU"),
    HAWAII                          ("HI"),
    IDAHO                           ("ID"),
    ILLINOIS                        ("IL"),
    INDIANA                         ("IN"),
    IOWA                            ("IA"),
    KANSAS                          ("KS"),
    KENTUCKY                        ("KY"),
    LOUISIANA                       ("LA"),
    MAINE                           ("ME"),
    MARSHALL_ISLANDS                ("MH"),
    MARYLAND                        ("MD"),
    MASSACHUSETTS                   ("MA"),
    MICHIGAN                        ("MI"),
    MINNESOTA                       ("MN"),
    MISSISSIPPI                     ("MS"),
    MISSOURI                        ("MO"),
    MONTANA                         ("MT"),
    NEBRASKA                        ("NE"),
    NEVADA                          ("NV"),
    NEW_HAMPSHIRE                   ("NH"),
    NEW_JERSEY                      ("NJ"),
    NEW_MEXICO                      ("NM"),
    NEW_YORK                        ("NY"),
    NORTH_CAROLINA                  ("NC"),
    NORTH_DAKOTA                    ("ND"),
    NORTHERN_MARIANA_ISLANDS        ("MP"),
    OHIO                            ("OH"),
    OKLAHOMA                        ("OK"),
    OREGON                          ("OR"),
    PALAU                           ("PW"),
    PENNSYLVANIA                    ("PA"),
    PUERTO_RICO                     ("PR"),
    RHODE_ISLAND                    ("RI"),
    SOUTH_CAROLINA                  ("SC"),
    SOUTH_DAKOTA                    ("SD"),
    TENNESSEE                       ("TN"),
    TEXAS                           ("TX"),
    UTAH                            ("UT"),
    VERMONT                         ("VT"),
    VIRGIN_ISLANDS                  ("VI"),
    VIRGINIA                        ("VA"),
    WASHINGTON                      ("WA"),
    WEST_VIRGINIA                   ("WV"),
    WISCONSIN                       ("WI"),
    WYOMING                         ("WY"),

    // Canadian Provinces
    ALBERTA                         ("AB"),
    BRITISH                         ("BC"),
    MANITOBA                        ("MB"),
    NEW_BRUNSWICK                   ("NB"),
    NEWFOUNDLAND_AND_LABRADOR       ("NL"),
    NORTHWEST_TERRITORIES           ("NT"),
    NOVA_SCOTIA                     ("NS"),
    NUNAVUT                         ("NU"),
    PRINCE_EDWARD_ISLAND            ("PE"),
    SASKATCHEWAN                    ("SK"),
    ONTARIO                         ("ON"),
    QUEBEC                          ("QC"),
    YUKON                           ("YT");

    private final String StateCode;

    States(String StateCode) {
        this.StateCode = StateCode;
    }

    public String getStateCode() {
        return StateCode;
    }

    private static final Map<String, String> nameToCodeMap = new HashMap<>();
    private static final Map<String, String> codeToNameMap = new HashMap<>();

    static {
        for (States state : States.values()) {
            String StateName = state.name().replace("_", " ");
            nameToCodeMap.put(StateName.toUpperCase(), state.StateCode);
            codeToNameMap.put(state.StateCode.toUpperCase(), StateName);
        }
    }

    public static String getStateCode(String fullName) {
        if (fullName == null) return null;
        return nameToCodeMap.get(fullName.trim().toUpperCase());
    }

    public static String getStateName(String shortCode) {
        if (shortCode == null) return null;
        return codeToNameMap.get(shortCode.trim().toUpperCase());
    }

    // Fuzzy match using Levenshtein distance
    public static String getShortCodeFuzzy(String inputName) {
        if (inputName == null || inputName.trim().isEmpty()) return null;

        String normalizedInput = inputName.trim().toUpperCase();
        int minDistance = Integer.MAX_VALUE;
        String bestMatch = null;

        for (String fullName : nameToCodeMap.keySet()) {
            int distance = levenshteinDistance(normalizedInput, fullName);
            if (distance < minDistance) {
                minDistance = distance;
                bestMatch = fullName;
            }
        }

        // Threshold to avoid bad matches
        return minDistance <= 3 ? nameToCodeMap.get(bestMatch) : null;
    }

    // Levenshtein distance algorithm
    private static int levenshteinDistance(String a, String b) {
        int[][] dp = new int[a.length() + 1][b.length() + 1];

        for (int i = 0; i <= a.length(); i++) {
            for (int j = 0; j <= b.length(); j++) {
                if (i == 0) {
                    dp[i][j] = j;
                } else if (j == 0) {
                    dp[i][j] = i;
                } else {
                    int cost = a.charAt(i - 1) == b.charAt(j - 1) ? 0 : 1;
                    dp[i][j] = Math.min(
                            Math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
                            dp[i - 1][j - 1] + cost
                    );
                }
            }
        }

        return dp[a.length()][b.length()];
    }
}
