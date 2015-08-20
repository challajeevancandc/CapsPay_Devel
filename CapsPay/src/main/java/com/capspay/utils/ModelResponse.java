package com.capspay.utils;

import java.io.Serializable;

public class ModelResponse<T> implements Serializable {

	private static final long serialVersionUID = 2424389733909852596L;

	private T data;
	/**
	 * status 0 -> means saved successfully
	 * status -1 -> means already exist this record
	 * status -2 -> means someone already updated this record
	 * status -3 -> means someone already deleted this record
	 * status -4 -> means someone already deleted this report group
	 */
	private int status;

	public ModelResponse(T data,int status) {
		this.data = data;
		this.status = status;
	}
	
	public T getData() {
		return data;
	}

	public void setData(T data) {
		this.data = data;
	}

	public int getStatus() {
		return status;
	}

	public void setStatus(int status) {
		this.status = status;
	}
	

}
