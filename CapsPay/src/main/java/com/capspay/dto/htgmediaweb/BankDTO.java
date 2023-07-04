package com.capspay.dto.htgmediaweb;

import com.fasterxml.jackson.databind.PropertyNamingStrategy;
import com.fasterxml.jackson.databind.annotation.JsonNaming;

@JsonNaming(PropertyNamingStrategy.UpperCamelCaseStrategy.class)
public class BankDTO {
	 private Integer BankID;
	 private String Name;
	 private String Account;
	 private boolean IsDefaultBank;
	 private boolean IsInactive;
	 private String BankCoaDetailString = "";
	 private String CashDetailDescription;
	 private Integer PRSusLocationID;
	 private Integer PRSusProductionID;
	 private Integer PRSusDetailID;
	 private String PRSusLocationAndDescription;
	 private String PRSusProductionAndDescription;
	 private String PRSusDetailAndDescription;
	 private boolean IsPrePrinted;


	 // Getter Methods 

	 public float getBankID() {
	  return BankID;
	 }

	 public String getName() {
	  return Name;
	 }

	 public String getAccount() {
	  return Account;
	 }

	 public boolean getIsDefaultBank() {
	  return IsDefaultBank;
	 }

	 public boolean getIsInactive() {
	  return IsInactive;
	 }

	 public String getBankCoaDetailString() {
	  return BankCoaDetailString;
	 }

	 public String getCashDetailDescription() {
	  return CashDetailDescription;
	 }

	 public float getPRSusLocationID() {
	  return PRSusLocationID;
	 }

	 public float getPRSusProductionID() {
	  return PRSusProductionID;
	 }

	 public float getPRSusDetailID() {
	  return PRSusDetailID;
	 }

	 public String getPRSusLocationAndDescription() {
	  return PRSusLocationAndDescription;
	 }

	 public String getPRSusProductionAndDescription() {
	  return PRSusProductionAndDescription;
	 }

	 public String getPRSusDetailAndDescription() {
	  return PRSusDetailAndDescription;
	 }

	 public boolean getIsPrePrinted() {
	  return IsPrePrinted;
	 }

	 // Setter Methods 

	 public void setBankID(Integer BankID) {
	  this.BankID = BankID;
	 }

	 public void setName(String Name) {
	  this.Name = Name;
	 }

	 public void setAccount(String Account) {
	  this.Account = Account;
	 }

	 public void setIsDefaultBank(boolean IsDefaultBank) {
	  this.IsDefaultBank = IsDefaultBank;
	 }

	 public void setIsInactive(boolean IsInactive) {
	  this.IsInactive = IsInactive;
	 }

	 public void setBankCoaDetailString(String BankCoaDetailString) {
	  this.BankCoaDetailString = BankCoaDetailString;
	 }

	 public void setCashDetailDescription(String CashDetailDescription) {
	  this.CashDetailDescription = CashDetailDescription;
	 }

	 public void setPRSusLocationID(Integer PRSusLocationID) {
	  this.PRSusLocationID = PRSusLocationID;
	 }

	 public void setPRSusProductionID(Integer PRSusProductionID) {
	  this.PRSusProductionID = PRSusProductionID;
	 }

	 public void setPRSusDetailID(Integer PRSusDetailID) {
	  this.PRSusDetailID = PRSusDetailID;
	 }

	 public void setPRSusLocationAndDescription(String PRSusLocationAndDescription) {
	  this.PRSusLocationAndDescription = PRSusLocationAndDescription;
	 }

	 public void setPRSusProductionAndDescription(String PRSusProductionAndDescription) {
	  this.PRSusProductionAndDescription = PRSusProductionAndDescription;
	 }

	 public void setPRSusDetailAndDescription(String PRSusDetailAndDescription) {
	  this.PRSusDetailAndDescription = PRSusDetailAndDescription;
	 }

	 public void setIsPrePrinted(boolean IsPrePrinted) {
	  this.IsPrePrinted = IsPrePrinted;
	 }
	}