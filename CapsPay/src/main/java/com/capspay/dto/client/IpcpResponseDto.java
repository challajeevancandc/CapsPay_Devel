package com.capspay.dto.client;
import org.apache.http.client.methods.CloseableHttpResponse;
public class IpcpResponseDto {
	
	private ActualResponce result;
	private CloseableHttpResponse response;
	public static class ActualResponce {
		private Boolean isSuccess;
		private String responseMessage;
		private Integer projectId;
		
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

		public Integer getProjectId() {
			return projectId;
		}

		public void setProjectId(Integer projectId) {
			this.projectId = projectId;
		}
	}
	
	public IpcpResponseDto(){}

	public ActualResponce getResult() {
		return result;
	}

	public void setResult(ActualResponce result) {
		this.result = result;
	}

	public CloseableHttpResponse getResponse() {
		return response;
	}

	public void setResponse(CloseableHttpResponse response) {
		this.response = response;
	}
}
