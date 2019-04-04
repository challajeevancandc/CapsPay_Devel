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
		var xmlStore = me.getStore('xmlContractTypeList');

		if (projectCmb.getValue()) {
			projectBenefitGroupListStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue()
			});
			projectBenefitGroupListStore.load(function(records, operation, success) {
				if (success) {
					if (projectBenefitGroupListStore != null) {
						xmlStore.load();
					} 
				}
			});
		}

		if (!Permission.getIsMasterAdmin()) {
			if (!Helper.isInternalUser()) {
				me.lookupReference('xmlContractTypeCmb').hide();
			} else if (!Permission.isUserAuthorized('ClProjectBenefitGroup_XML_Contract_Type', null)) {
				me.lookupReference('xmlContractTypeCmb').disable();
			}
		}
	},

	onBenefitGroupSelect : function(field, newValue, oldValue) {
		var me = this;
		if (field.getSelectedRecord()) {
			me.lookupReference('refDescription').setValue(field.getSelectedRecord().get('description'));
			var benefitGroup = field.getSelectedRecord().get('benefitGroup');
			if (benefitGroup != "SAGPPHP"  && benefitGroup != "AFTRA") {
				Ext.getCmp('usernameID').setValue('');
				me.lookupReference('xmlContractTypeCmb').disable();
				me.lookupReference('xmlContractTypeCmb').reset();
			} else {
				if (!Permission.isUserAuthorized('ClProjectBenefitGroup_XML_Contract_Type', null)) {
					me.lookupReference('xmlContractTypeCmb').disable();
				} else {
					me.lookupReference('xmlContractTypeCmb').enable();
				}
				var projectBenefitGroupListStore = me.getStore('projectBenefitGroupList');
				var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
				var xmlStore = me.getStore('xmlContractTypeList');
				var xmlSAGAFRAStore = me.getStore('xmlContractTypeSAGANDAFTRAList');

				var projBenefitGrpArray = [];

				if (projectBenefitGroupListStore.getData().length >= 0) {
					projectBenefitGroupListStore.each(function(record,idx){
						console.log(record.get('xmlContractTypeId')); 
						if(record.get('xmlContractTypeId') != 0) {projBenefitGrpArray.push(record.get('xmlContractTypeId'));}

					});

					if(projBenefitGrpArray.length < 1 ) {
						xmlSAGAFRAStore.getProxy().setExtraParams({
							'projectId' : projectCmb.getValue()
						});
						xmlSAGAFRAStore.load(function(records, operation, success) {
							if (success) {
								if (records.length > 0) {
									if(!Ext.Array.contains(projBenefitGrpArray, xmlSAGAFRAStore.first().data.xmlContractTypeId)) {
										me.lookupReference('xmlContractTypeCmb').select(xmlSAGAFRAStore.first().data.xmlContractTypeId);
										me.lookupReference('xmlContractTypeCmb').fireEvent('select');
										if(xmlSAGAFRAStore.first().data.xmlContractTypeId != 0) {
											Ext.getCmp('usernameID').setValue('Default');
										} 
									}
								}
							}
						});
					}
				} 
			}
		}
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('xmlContractTypeCmb').disable();
		me.resetFormFields(me.lookupReference('projectBenefitGroupForm'));
	},
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('xmlContractTypeCmb').disable();
		me.reloadGrid(me.lookupReference('projectBenefitGroupGrid'), me.lookupReference('projectBenefitGroupForm'));
	},	
//	Saving/Updating the form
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
		if ((benefitGroupCmb == "SAGPPHP" || benefitGroupCmb == "AFTRA")) {
			if (Ext.isEmpty(me.lookupReference('xmlContractTypeCmb').getValue())) {
				Helper.showMessage("Error", "'XML CONTRACT TYPE' must be chosen for SAGPPHP or AFTRA benefit group", null, Ext.MessageBox.ERROR);
				return false;
			}
			if (Ext.isEmpty(me.lookupReference('refSignatoryName').getValue())) {
				Helper.showMessage("Error", "Signatory Name cannot be empty for SAGPPHP and AFTRA benefit group", null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	},

	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									}
									me.lookupReference('xmlContractTypeCmb').disable();
								} else {
									me.reloadGrid(currentGrid, currentForm);
								}
							} else {
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	}
});
