package com.capspay.dto.mastertax;


import lombok.Data;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

@Data
public class EmployeeMaster {
    private char recordType;               // m_RecordType
    private String subType;                // m_SubType
    private String payrollCode;            // m_PayrollCode
    private String field4;                 // m_Field4
    private String employeeNumber;         // m_EmployeeNumber
    private String socialSecurityNumber;   // m_SocialSecurityNumber
    private String lastName;               // m_LastName
    private String firstName;              // m_FirstName
    private String middleName;             // m_MiddleName
    private String suffix;                 // m_Suffix
    private String streetAddress;          // m_StreetAddress
    private String streetAddressLine2;     // m_StreetAddressLine2
    private String city;                   // m_City
    private String state;                  // m_State
    private String zipCode;                // m_ZipCode
    private String zipCodeExtension;       // m_ZipCodeExtension
    private String gender;                 // m_Gender
    private LocalDate hireDate;            // m_HireDate
    private LocalDate terminationDate;     // m_TerminationDate
    private String birthYear;              // m_BirthYear
    private String birthDate;              // m_BirthDate
    private char citizenship;              // m_Citizenship
    private String taxId;                  // m_TaxID
    private String companyName;            // m_CompanyName
    private String driversLicenseNumber;   // m_DriversLicenseNumber
    private String field25;                // m_Field25

    // ===== Default constructor (mirrors C# defaults) =====
    public EmployeeMaster() {
        this.recordType = '6';
        this.subType = "00";
        this.payrollCode = "";
        this.clear();
    }

    // ===== Clear method (reset everything like C# Clear()) =====
    public void clear() {
        this.field4 = "";
        this.employeeNumber = "";
        this.socialSecurityNumber = "";
        this.lastName = "";
        this.firstName = "";
        this.middleName = "";
        this.suffix = "";
        this.streetAddress = "";
        this.streetAddressLine2 = "";
        this.city = "";
        this.state = "";
        this.zipCode = "";
        this.zipCodeExtension = "";
        this.gender = "";
        this.hireDate = null;
        this.terminationDate = null;
        this.birthYear = "";
        this.birthDate = "";
        this.citizenship = ' ';
        this.taxId = "";
        this.companyName = "";
        this.driversLicenseNumber = "";
        this.field25 = "";
    }

    // ===== RTS Line Formatter =====
    public String getRecord() {
        String hire = (hireDate != null) ? hireDate.format(DateTimeFormatter.ofPattern("yyyyMMdd")) : "";
        String term = (terminationDate != null) ? terminationDate.format(DateTimeFormatter.ofPattern("yyyyMMdd")) : "";

        return String.format(
                "%c00|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%c|%s|%s|%s|%s",
                recordType, subType, payrollCode, field4,
                employeeNumber, socialSecurityNumber, lastName, firstName, middleName, suffix,
                streetAddress, streetAddressLine2, city, state,
                zipCode, zipCodeExtension, gender,
                hire, term, birthYear, birthDate,
                citizenship, taxId, companyName, driversLicenseNumber, field25
        );
    }
}
