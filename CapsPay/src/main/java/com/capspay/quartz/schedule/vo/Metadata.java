package com.capspay.quartz.schedule.vo;

public class Metadata {
	 private String id;
	 private String name;
	 private float dataType;
	 private boolean isActive;
	 private boolean isPII;
	 private float fieldLength;
	 private boolean isAutoComplete;
	 private String dataAttribute;
	 private String displayName;
	 private boolean isIndexed;
	 private boolean isList;
	 private float displayOrder;
	 private boolean isRequired;


	 // Getter Methods 

	 public String getId() {
	  return id;
	 }

	 public String getName() {
	  return name;
	 }

	 public float getDataType() {
	  return dataType;
	 }

	 public boolean getIsActive() {
	  return isActive;
	 }

	 public boolean getIsPII() {
	  return isPII;
	 }

	 public float getFieldLength() {
	  return fieldLength;
	 }

	 public boolean getIsAutoComplete() {
	  return isAutoComplete;
	 }

	 public String getDataAttribute() {
	  return dataAttribute;
	 }

	 public String getDisplayName() {
	  return displayName;
	 }

	 public boolean getIsIndexed() {
	  return isIndexed;
	 }

	 public boolean getIsList() {
	  return isList;
	 }

	 public float getDisplayOrder() {
	  return displayOrder;
	 }

	 public boolean getIsRequired() {
	  return isRequired;
	 }

	 // Setter Methods 

	 public void setId(String id) {
	  this.id = id;
	 }

	 public void setName(String name) {
	  this.name = name;
	 }

	 public void setDataType(float dataType) {
	  this.dataType = dataType;
	 }

	 public void setIsActive(boolean isActive) {
	  this.isActive = isActive;
	 }

	 public void setIsPII(boolean isPII) {
	  this.isPII = isPII;
	 }

	 public void setFieldLength(float fieldLength) {
	  this.fieldLength = fieldLength;
	 }

	 public void setIsAutoComplete(boolean isAutoComplete) {
	  this.isAutoComplete = isAutoComplete;
	 }

	 public void setDataAttribute(String dataAttribute) {
	  this.dataAttribute = dataAttribute;
	 }

	 public void setDisplayName(String displayName) {
	  this.displayName = displayName;
	 }

	 public void setIsIndexed(boolean isIndexed) {
	  this.isIndexed = isIndexed;
	 }

	 public void setIsList(boolean isList) {
	  this.isList = isList;
	 }

	 public void setDisplayOrder(float displayOrder) {
	  this.displayOrder = displayOrder;
	 }

	 public void setIsRequired(boolean isRequired) {
	  this.isRequired = isRequired;
	 }
	}