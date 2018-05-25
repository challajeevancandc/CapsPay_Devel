/**
 * view controller of project's ProjectBenefitGroup detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbenefitgroup.ProjectBenefitGroupController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.project-projectbenefitgroup-viewctrl',

	populateProjectBenefitGroupListBasedUponProject : function() {
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var projectBenefitGroupListStore = me.getStore('projectBenefitGroupList');

		if (projectCmb.getValue()) {
			projectBenefitGroupListStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue()
			});
			projectBenefitGroupListStore.load();
		}
		
		if (!Permission.getIsMasterAdmin()) {
			if (!Helper.isInternalUser()) {
				me.lookupReference('xmlContractTypeCmb').disable();
			} else if (!Permission.isUserAuthorized('ClProjectBenefitGroup_XML_Contract_Type', null)) {
				me.lookupReference('xmlContractTypeCmb').disable();
			}
		}
	},
	onBenefitGroupSelect : function(field, newValue, oldValue) {
		var me = this;
		if (field.getSelectedRecord()) {
			me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('projectBenefitGroupForm');
		me.currentGrid = me.lookupReference('projectBenefitGroupGrid');
		var projectHeaderCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();

		formFieldValues.projectId = projectHeaderCmb.getValue();
		formFieldValues.benefitGroup = me.lookupReference('benefitGroupCmb').getRawValue();
		if (me.lookupReference('benefitGroupCmb').getSelectedRecord() != undefined) {
			formFieldValues.description = me.lookupReference('benefitGroupCmb').getSelectedRecord().get('description');
		}
		formFieldValues.xmlContractTypeId = me.lookupReference('xmlContractTypeCmb').getValue();
		formFieldValues.xmlContractTypeName = me.lookupReference('xmlContractTypeCmb').getRawValue();
		formFieldValues.benefitProject = me.lookupReference('benefitProjectListCmb').getRawValue();
		formFieldValues.benefitSubProject = me.lookupReference('benefitSubProjectListCmb').getRawValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid() && me.isValidContent()) {
			if (formFieldValues.projectBenefitGroupId != null && formFieldValues.projectBenefitGroupId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},
	
	isValidContent : function() {
		var me = this;
		var benefitGroupCmb = me.lookupReference('benefitGroupCmb').getRawValue();
		if ((benefitGroupCmb == "SAGPPHP" || benefitGroupCmb == "AFTRA") && Ext.isEmpty(me.lookupReference('xmlContractTypeCmb').getValue())) {
			Helper.showMessage("Error", "'XML CONTRACT TYPE' must be chosen for SAGPPHP or AFTRA benefit group", null, Ext.MessageBox.ERROR);
			return false;
		}
		return true;
	}
});
