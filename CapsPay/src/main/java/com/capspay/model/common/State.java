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
@Table(name = "pr_tax_states")
public class State implements Serializable {

	private static final long serialVersionUID = 6008944594536669518L;
	
	public static final String GET_STATE_LIST = "State.getStateList";
	
	@Id
	@GeneratedValue(strategy=GenerationType.IDENTITY)
	@Column(name = "state_num")
	private Long id;
	
	@Column(name = "state")
	private String state;
	
	@Column(name = "name")
	private String name;
		
	public Long getId() {
		return id;
	}

	public void setId(Long id) {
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

}
