/**
 * 
 */
package com.capspay.dto.security;

import java.io.Serializable;

/**
 * @author vyella
 *
 */
public class URLInfoDTO implements Serializable {
	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;

	private Integer urlId;
	
	private String url;

	public Integer getUrlId() {
		return urlId;
	}

	public void setUrlId(Integer urlId) {
		this.urlId = urlId;
	}

	public String getUrl() {
		return url;
	}

	public void setUrl(String url) {
		this.url = url;
	}
}
