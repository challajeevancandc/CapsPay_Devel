package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * model for set up DiskFormat
 * 
 * @author pdevi
 * 
 */

@NamedQueries({ 
	@NamedQuery(name = "DiskFormat.getDiskFormatList", 
							query = "SELECT d FROM DiskFormat d WHERE d.deleted = 0  ORDER BY d.diskFormat,d.amCustomerNumber") 
	})


@Entity
@Table(name = "ax_disk_format")
public class DiskFormat implements Serializable {

	private static final long serialVersionUID = -4170488235785232599L;
	public static final String GET_DISK_FORMAT_LIST = "DiskFormat.getDiskFormatList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idDisk_format")
	private Long diskFormatId;

	@Column(name = "disk_format")
	private String diskFormat;

	@Column(name = "am_customer_num")
	private String amCustomerNumber;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	

	public Long getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Long diskFormatId) {
		this.diskFormatId = diskFormatId;
	}

	public String getDiskFormat() {
		return diskFormat;
	}

	public void setDiskFormat(String diskFormat) {
		this.diskFormat = diskFormat;
	}

	public String getAmCustomerNumber() {
		return amCustomerNumber;
	}

	public void setAmCustomerNumber(String amCustomerNumber) {
		this.amCustomerNumber = amCustomerNumber;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
