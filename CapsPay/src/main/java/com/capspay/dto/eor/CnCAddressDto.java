package com.capspay.dto.eor;
import java.io.Serializable;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
public class CnCAddressDto {

		private static final long serialVersionUID = 1L;

		private String address1 = EMPTY_STRING;

		private String address2 = EMPTY_STRING;

		private String city = EMPTY_STRING;

		private String state = EMPTY_STRING;

		private String zip = EMPTY_STRING;
		
		private String latitude = EMPTY_STRING;
		
		private String longitude = EMPTY_STRING;
		
		private String pSDCode = EMPTY_STRING;
		
		private String pSDRate = EMPTY_STRING;
		

		public String getAddress1() {
			return address1;
		}

		public void setAddress1(String address1) {
			this.address1 = address1;
		}

		public String getAddress2() {
			return address2;
		}

		public void setAddress2(String address2) {
			this.address2 = address2;
		}

		public String getCity() {
			return city;
		}

		public void setCity(String city) {
			this.city = city;
		}

		public String getState() {
			return state;
		}

		public void setState(String state) {
			this.state = state;
		}

		public String getZip() {
			return zip;
		}

		public void setZip(String zip) {
			this.zip = zip;
		}

		public String getpSDCode() {
			return pSDCode;
		}

		public void setpSDCode(String pSDCode) {
			this.pSDCode = pSDCode;
		}

		public String getpSDRate() {
			return pSDRate;
		}

		public void setpSDRate(String pSDRate) {
			this.pSDRate = pSDRate;
		}

}
