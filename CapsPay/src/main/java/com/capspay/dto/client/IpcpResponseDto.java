package com.capspay.dto.client;

public class IpcpResponseDto {
	
	private ActualResponce result;
	
	public static class ActualResponce {
		private Boolean isSuccess;
		private String responseMessage;
		private Integer id;
		
		public ActualResponce() {}

		public Boolean getIsSuccess() {
			return isSuccess;
		}

		public void setIsSuccess(Boolean isSuccess) {
			this.isSuccess = isSuccess;
		}

		public String getResponseMessage() {
			return responseMessage;
		}

		public void setResponseMessage(String responseMessage) {
			this.responseMessage = responseMessage;
		}

		public Integer getId() {
			return id;
		}

		public void setId(Integer id) {
			this.id = id;
		}
	}
	
	public IpcpResponseDto(){}

	public ActualResponce getResult() {
		return result;
	}

	public void setResult(ActualResponce result) {
		this.result = result;
	}

	
}
