package com.capspay.dto.eor;

import com.fasterxml.jackson.annotation.JsonIgnore;

import java.io.Serializable;

public class EorRecordDto implements Serializable {

    private static final long serialVersionUID = -58069462472106973L;

    private Integer clientId;
    private Integer projectId;
    private String firstName;
    private String lastName;
    private String email;
    private String phone1;
    private String phone2;
    private Integer eorId;
    private Integer eorEmployeeId;
    private String employeeType;
    private Integer employeeTypeId;

    @JsonIgnore
    private Integer totalRecords; // used once, ignored in output if needed

    public Integer getClientId() {
        return clientId;
    }

    public void setClientId(Integer clientId) {
        this.clientId = clientId;
    }

    public Integer getProjectId() {
        return projectId;
    }

    public void setProjectId(Integer projectId) {
        this.projectId = projectId;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPhone1() {
        return phone1;
    }

    public void setPhone1(String phone1) {
        this.phone1 = phone1;
    }

    public String getPhone2() {
        return phone2;
    }

    public void setPhone2(String phone2) {
        this.phone2 = phone2;
    }

    public Integer getEorId() {
        return eorId;
    }

    public void setEorId(Integer eorId) {
        this.eorId = eorId;
    }

    public Integer getEorEmployeeId() {
        return eorEmployeeId;
    }

    public void setEorEmployeeId(Integer eorEmployeeId) {
        this.eorEmployeeId = eorEmployeeId;
    }

    public String getEmployeeType() {
        return employeeType;
    }

    public void setEmployeeType(String employeeType) {
        this.employeeType = employeeType;
    }

    public Integer getEmployeeTypeId() {
        return employeeTypeId;
    }

    public void setEmployeeTypeId(Integer employeeTypeId) {
        this.employeeTypeId = employeeTypeId;
    }

    public Integer getTotalRecords() {
        return totalRecords;
    }

    public void setTotalRecords(Integer totalRecords) {
        this.totalRecords = totalRecords;
    }

    @Override
    public String toString() {
        final StringBuilder sb = new StringBuilder("EorRecordDto{");
        sb.append("clientId=").append(clientId);
        sb.append(", projectId=").append(projectId);
        sb.append(", firstName='").append(firstName).append('\'');
        sb.append(", lastName='").append(lastName).append('\'');
        sb.append(", email='").append(email).append('\'');
        sb.append(", phone1='").append(phone1).append('\'');
        sb.append(", phone2='").append(phone2).append('\'');
        sb.append(", eorId=").append(eorId);
        sb.append(", eorEmployeeId=").append(eorEmployeeId);
        sb.append(", employeeType='").append(employeeType).append('\'');
        sb.append(", employeeTypeId=").append(employeeTypeId);
        sb.append(", totalRecords=").append(totalRecords);
        sb.append('}');
        return sb.toString();
    }
}