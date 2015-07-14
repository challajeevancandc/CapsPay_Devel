package com.capspay.utils;

import com.google.gson.Gson;

/**
 * Class to return the Json Response Object on Create/Update/Delete Operation
 * 
 * @author kshahu
 * 
 */
public class ResponseMsg {
	public ResponseMsg() {
	}

	private boolean success = ApplicationConstants.SUCCESS;
	private String msg = ApplicationConstants.SAVE_MSG;

	public boolean getSuccess() {
		return success;
	}

	public void setSuccess(boolean success) {
		this.success = success;
	}

	public String getMsg() {
		return msg;
	}

	public void setMsg(String msg) {
		this.msg = msg;
	}

	public String getJsonResponse(ResponseMsg resMsg, boolean isSuccess,
			String msg) {
		Gson json = new Gson();
		resMsg.setSuccess(isSuccess);
		resMsg.setMsg(msg);
		String res = json.toJson(resMsg);
		return res;
	}
}
