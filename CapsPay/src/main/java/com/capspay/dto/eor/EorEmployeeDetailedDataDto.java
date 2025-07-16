package com.capspay.dto.eor;

import java.util.List;

public class EorEmployeeDetailedDataDto extends EorEmployeeDataDto {

    private List<EorEmployeeW4StateDto> eorEmployeeW4StateList;
    private List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateList;
    private List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositList;


    public List<EorEmployeeW4StateDto> getEorEmployeeW4StateList() {
        return this.eorEmployeeW4StateList;
    }

    public EorEmployeeDetailedDataDto setEorEmployeeW4StateList(final List<EorEmployeeW4StateDto> eorEmployeeW4StateList) {
        this.eorEmployeeW4StateList = eorEmployeeW4StateList;
        return this;
    }

    public List<EorEmployeeCorporationStateDto> getEorEmployeeCorporationStateList() {
        return this.eorEmployeeCorporationStateList;
    }

    public EorEmployeeDetailedDataDto setEorEmployeeCorporationStateList(final List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateList) {
        this.eorEmployeeCorporationStateList = eorEmployeeCorporationStateList;
        return this;
    }

    public List<EorEmployeeDirectDepositDto> getEorEmployeeDirectDepositList() {
        return this.eorEmployeeDirectDepositList;
    }

    public EorEmployeeDetailedDataDto setEorEmployeeDirectDepositList(final List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositList) {
        this.eorEmployeeDirectDepositList = eorEmployeeDirectDepositList;
        return this;
    }
}