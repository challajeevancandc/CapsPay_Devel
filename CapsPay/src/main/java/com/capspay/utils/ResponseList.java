package com.capspay.utils;

import java.io.Serializable;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.capspay.dto.setup.ContractDto;

/*public class ResponseList {

	public static Map<String, Object> mapOK(List<ContractDto> contracts,
			Long total) {

		Map<String, Object> modelMap = new HashMap<String, Object>(3);
		modelMap.put("total", total);
		modelMap.put("data", contracts);
		modelMap.put("success", true);

		return modelMap;
	}
}*/

public class ResponseList<T> implements Serializable {
	
	private static final long serialVersionUID = -4158159925454762051L;
	
	private Long total;
	private T data;
	private Boolean success;
	
	public ResponseList(T data,Long total,Boolean success) {
	        this.data = data;
	        this.total = total;
	        this.success = success;
	    }

	

	public T getData() {
		return data;
	}



	public void setData(T data) {
		this.data = data;
	}



	public Long getTotal() {
		return total;
	}



	public void setTotal(Long total) {
		this.total = total;
	}

	 public Boolean getSuccess() {
			return success;
		}



		public void setSuccess(Boolean success) {
			this.success = success;
		}

	

}
