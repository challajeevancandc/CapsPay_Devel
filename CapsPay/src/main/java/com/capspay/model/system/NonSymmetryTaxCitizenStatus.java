package com.capspay.model.system;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Pr_Tax_Non_Symmetry_Citizen_Status")
@Data
@Setter
@Getter
public class NonSymmetryTaxCitizenStatus implements Serializable {

    private static final long serialVersionUID = 9008975011471560979L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Tax_Non_Symmetry_Citizen_Status_id")
    private Integer nonSymmetryTaxCitizenStatusId;

    @Column(name = "Tax_Non_Symmetry_Id")
    private Integer nonSymmetryTaxId;

    @Column(name = "Tax_Non_Symmetry_Citizen_Status")
    private String nonSymmetryTaxCitizenStatus;

    @Column(name = "Is_Deleted")
    private Integer deleted;

    @Column(name = "Update_Count")
    private Integer updateCount;

    @Column(name = "Updated_On")
    private Date updateDatetime;

    @Column(name = "Updated_By")
    private Integer updateUser;
}
