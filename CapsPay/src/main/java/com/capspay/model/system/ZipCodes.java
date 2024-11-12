package com.capspay.model.system;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;

@Entity
@Table(name = "Zip_Codes")
public class ZipCodes implements Serializable {
    private static final long serialVersionUID = 2055626922012384863L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Zip_Code_Id")
    private Integer zipCodeId;

    @Column(name = "Zip_Code")
    private String zipCode;

    @Column(name = "Is_Deleted")
    private Integer deleted;

    @Column(name = "Created_On")
    private Date createDatetime;

    @Column(name = "Created_By")
    private Integer createdUser;

    public Integer getZipCodeId() {
        return zipCodeId;
    }

    public void setZipCodeId(Integer zipCodeId) {
        this.zipCodeId = zipCodeId;
    }

    public String getZipCode() {
        return zipCode;
    }

    public void setZipCode(String zipCode) {
        this.zipCode = zipCode;
    }

    public Integer getDeleted() {
        return deleted;
    }

    public void setDeleted(Integer deleted) {
        this.deleted = deleted;
    }

    public Date getCreateDatetime() {
        return createDatetime;
    }

    public void setCreateDatetime(Date createDatetime) {
        this.createDatetime = createDatetime;
    }

    public Integer getCreatedUser() {
        return createdUser;
    }

    public void setCreatedUser(Integer createdUser) {
        this.createdUser = createdUser;
    }
}
