package com.capspay.dto.eor;

import com.fasterxml.jackson.annotation.JsonIgnore;

import java.io.Serializable;

public class EorRecordDto implements Serializable {

    private static final long serialVersionUID = -58069462472106973L;

    private Integer clientId;
    private String firstName;
    private String lastName;
    private String email;
    private String ssn;
    private String phone1;

    @JsonIgnore
    private Integer totalRecords; // used once, ignored in output if needed

    public Integer getClientId() {
        return clientId;
    }

    public void setClientId(Integer clientId) {
        this.clientId = clientId;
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

    public String getSsn() { return ssn; }

    public void setSsn(String ssn) { this.ssn = ssn; }

    public String getPhone1() {
        return phone1;
    }

    public void setPhone1(String phone1) {
        this.phone1 = phone1;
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
        sb.append(", firstName='").append(firstName).append('\'');
        sb.append(", lastName='").append(lastName).append('\'');
        sb.append(", email='").append(email).append('\'');
        sb.append(", ssn=").append(ssn);
        sb.append(", phone1='").append(phone1).append('\'');
        sb.append(", totalRecords=").append(totalRecords);
        sb.append('}');
        return sb.toString();
    }
}