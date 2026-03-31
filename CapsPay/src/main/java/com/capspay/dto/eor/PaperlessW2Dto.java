package com.capspay.dto.eor;

import java.io.Serializable;

import com.fasterxml.jackson.annotation.JsonProperty;

public class PaperlessW2Dto implements Serializable {

		private static final long serialVersionUID = 7566433583258245470L;
		@JsonProperty
		private String pID;
		@JsonProperty
		private Integer w2PaperlessOptIn;
		@JsonProperty
		private Integer userId;
		
		
		public String getPID() {
			return pID;
		}
		public void setPID(String pID) {
			this.pID = pID;
		}
		
		public Integer getUserId() {
			return userId;
		}
		public void setUserId(Integer userId) {
			this.userId = userId;
		}
		public Integer getW2PaperlessOptIn() {
			return w2PaperlessOptIn;
		}
		public void setW2PaperlessOptIn(Integer w2PaperlessOptIn) {
			this.w2PaperlessOptIn = w2PaperlessOptIn;
		}				
}
