package com.capspay.model.common;

import java.io.Serializable;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * model for set up BenefitGroup
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "cc_benefit_group")
public class BenefitGroup implements Serializable {

	private static final long serialVersionUID = -958251371501648570L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idbenefit_group")
	private Long id;

	@Column(name = "benefit_group")
	private String benefitGroup;

	@Column(name = "description")
	private String description;

	@Column(name = "Deleted")
	private Integer deleted;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getBenefitGroup() {
		return benefitGroup;
	}

	public void setBenefitGroup(String benefitGroup) {
		this.benefitGroup = benefitGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

}
