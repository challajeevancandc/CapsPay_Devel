package com.capspay.model.system;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;

@Entity
@Table(name = "Zip_Codes_Location")
public class ZipCodesLocation implements Serializable {
    private static final long serialVersionUID = 2055626922012384863L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Zip_Codes_Location_Id")
    private Integer zipCodesLocationId;

    @Column(name = "Zip_Code_Id")
    private Integer zipCodeId;

    @Column(name = "Location_Id")
    private Integer locationId;

    @Column(name = "Is_Deleted")
    private Integer deleted;

    @Column(name = "Created_On")
    private Date createDatetime;

    @Column(name = "Created_By")
    private Integer createdUser;

    @Column(name = "Update_Count")
    private Integer updateCount;

    @Column(name = "Updated_On")
    private Date updateDatetime;

    @Column(name = "Updated_By")
    private Integer updateUser;

    public Integer getZipCodesLocationId() {
        return zipCodesLocationId;
    }

    public void setZipCodesLocationId(Integer zipCodesLocationId) {
        this.zipCodesLocationId = zipCodesLocationId;
    }

    public Integer getZipCodeId() {
        return zipCodeId;
    }

    public void setZipCodeId(Integer zipCodeId) {
        this.zipCodeId = zipCodeId;
    }

    public Integer getLocationId() {
        return locationId;
    }

    public void setLocationId(Integer locationId) {
        this.locationId = locationId;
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

    public Integer getUpdateCount() {
        return updateCount;
    }

    public void setUpdateCount(Integer updateCount) {
        this.updateCount = updateCount;
    }

    public Date getUpdateDatetime() {
        return updateDatetime;
    }

    public void setUpdateDatetime(Date updateDatetime) {
        this.updateDatetime = updateDatetime;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }
}
