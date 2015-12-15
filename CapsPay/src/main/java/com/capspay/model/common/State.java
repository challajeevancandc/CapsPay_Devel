package com.capspay.model.common;

import java.io.Serializable;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name="State.getStateList" , 
	                      query="SELECT s FROM State s ORDER BY s.name")
})

@Entity
@Table(name = "Pr_Tax_States")
public class State implements Serializable {

	private static final long serialVersionUID = 6008944594536669518L;
	
	public static final String GET_STATE_LIST = "State.getStateList";
	
	@Id
	@GeneratedValue(strategy=GenerationType.IDENTITY)
	@Column(name = "State_Num")
	private Integer id;
	
	@Column(name = "State_Code")
	private String state;
	
	@Column(name = "State_Name")
	private String name;
	
	@Column(name = "Is_Default_Fed_W4")
	private int isDefaultFedW4;
		
	public Integer getId() {
		return id;
	}

	public void setId(Integer id) {
		this.id = id;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getName() {
		return this.state+" - "+name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public int getIsDefaultFedW4() {
		return isDefaultFedW4;
	}

	public void setIsDefaultFedW4(int isDefaultFedW4) {
		this.isDefaultFedW4 = isDefaultFedW4;
	}
 
}
