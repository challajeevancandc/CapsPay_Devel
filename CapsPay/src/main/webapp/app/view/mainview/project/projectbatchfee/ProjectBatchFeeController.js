/**
 * Project - ProjectBatchFee detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectbatchfee.ProjectBatchFeeController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.project-projectbatchfee-viewctrl',
	
	 projectBatchFeeId: null,
	currentEffectiveDate : null,
	formFieldValues : '',
	// On Grid Data selection populate detail form
	
	onEffectiveSelectDate : function(combo, record, eOpts) {
		var me = this;
		// Helper.showProgressWin('Loading...','Please wait...');
		me.showProgressWindow('Updating, please wait...', 'Updating...');
		me.lookupReference('effectiveDate').setValue(record.get('effectiveDate'));
		me.fetchProjBatchFeeDetail(me.feeTypeId, record.get('effectiveDate').toString());
	   me.currentEffectiveDate = record.get('effectiveDate');// Ext.util.Format.date(new Date(record.get('effectiveDate')), Helper.getDefaultDateFormat());
	},
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference(me.getView().formReference);
			me.enableButtonsOnRecordSelection(me.currentForm);
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling me mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			//me.enableButtonsOnRecordSelection(me.currentForm);
			
			me.feeTypeId = selectedRecord.get('feeTypeId');
		  var effectiveDate = selectedRecord.get('effectiveDate');
			// Load effective dated rows combo store
			var projBatchFeeEfectiveDateComboStore = me.getStore('ProjectBatchFeeEfectiveDateComboList');
			projBatchFeeEfectiveDateComboStore.getProxy().setExtraParams({
				feeTypeId : selectedRecord.get('feeTypeId')
			}); 
			projBatchFeeEfectiveDateComboStore.load(function(records, operation, success) {
				if (success) {
					if (records.length > 0) {
						// load change of day rule detail
						me.fetchProjBatchFeeDetail(selectedRecord.get('feeTypeId'), effectiveDate);
					}else{
						me.lookupReference('effectiveDateList').select();
					}
				}
			}); 
			
		}
	},
	
	fetchProjBatchFeeDetail : function(feeTypeId, effectiveDate) {
		var me = this;
		var paramsObject = '';
		if (effectiveDate == null) {
			paramsObject = {
				'feeTypeId' : feeTypeId
			};
		} else {
			paramsObject = {
				'feeTypeId' : feeTypeId,
				'effectiveDate' : effectiveDate
			};
		}
	  var projBatchFeeDetailStore = Helper.getStoreObject('projectBatchFeeController/getclientDetails', 'CapsPay.model.project.ProjectBatchFee', paramsObject, false);
	   projBatchFeeDetailStore.load(function(records, operation, success) {
			if (success) { 
				Ext.MessageBox.hide();
				
				if (operation._response.responseText != "" && operation._response.responseText != undefined) { 
					// change of day detail data
					var projBatchDetailData = records;
					if (projBatchDetailData) {
						var effectiveDate = new Date();
						// populate the change of day detail
						for (var i = 0; i < projBatchDetailData.length; i++ ) {
							var projBatchDetailModel = Ext.create('CapsPay.model.project.ProjectBatchFee');
							Ext.apply(projBatchDetailModel.data, projBatchDetailData[i].data);
							if (projBatchDetailModel.get('effectiveDate')) {
								effectiveDate = projBatchDetailModel.get('effectiveDate');// Ext.util.Format.date(new Date(projBatchDetailModel.get('effectiveDate')), Helper.getDefaultDateFormat());
								me.currentEffectiveDate = effectiveDate;
							}
							me.lookupReference('effectiveDate').setValue(new Date(effectiveDate));
							if (me.lookupReference('effectiveDateList').getStore().getCount() > 0) {
								var effectiveDateListStore = me.lookupReference('effectiveDateList').getStore();
								var index = effectiveDateListStore.findExact('effectiveDate', effectiveDate);
								if (index > -1) {
									me.lookupReference('effectiveDateList').select(effectiveDateListStore.getAt(index));
								}
							}
							me.lookupReference('projectBatchFeeForm').loadRecord(projBatchDetailModel);
					//	me.lookupReference('clientfeeEffectiveForm').loadRecord(projBatchDetailModel);
						}
					}
				} 
			} 
		});
	},
	
	
	
	
	
	populateProjectFeeListBasedOnProjectId : function() {
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var projectFeeListStore = me.getStore('projectBatchFeeList');
		if (projectCmb.getValue()) {
			projectFeeListStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue()
			});
			projectFeeListStore.load();
		}
		me.setTrackingKeys();
	},
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('projectBatchFeeForm');
		me.currentGrid = me.lookupReference('projectBatchFeeGrid');
		var projectHeaderCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		me.formFieldValues = formFieldValues;
		formFieldValues.projectId = projectHeaderCmb.getValue();
		
		var effeticeDateListStore = me.lookupReference('effectiveDateList').getStore();
		if (me.lookupReference('feeTypeCombo').getSelectedRecord()) {
			formFieldValues.feeType = me.lookupReference('feeTypeCombo').getSelectedRecord().get('feeType');
		}
		
		if (me.currentForm.isValid() && me.isProjectBatchFeeValid()) {
			
			if (me.formFieldValues.projectBatchFeeId != '' && me.lookupReference('effectiveDate').getValue() != undefined && effeticeDateListStore.getCount() > 0 ) {
				if (me.currentEffectiveDate != me.lookupReference('effectiveDate').getRawValue()) {
					var recordIndex = effeticeDateListStore.findExact('effectiveDate', me.lookupReference('effectiveDate').getRawValue());
					if (recordIndex > -1) {
						Helper.showMessage('Information', 'That effective date already exist - select it from the drop-down before making changes', null, Ext.MessageBox.INFO);
					} else { // create new effective date
						// me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
						me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm',formFieldValues.projectId);
					}
				} else { // update record
					me.save(me);
				}
			} else { // new record
				me.getConfirmation('Do you want to create a new effective-dated row?', 'Confirm',formFieldValues.projectId);
			}
		  }
		
		/*if (me.currentForm.isValid() && me.isProjectBatchFeeValid()) {
			// update the record
			if (formFieldValues.projectBatchFeeId != null && formFieldValues.projectBatchFeeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}*/
	},
	
	// Common code to display the confirmation message before submision of form
	getConfirmation : function(confirmationMsg, title, projectId) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// submiting the record
					if (projectId != '' && projectId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, true);
					}
					me.save(me);
				} else {
					if (projectId != '' && projectId != undefined) {
						me.formFieldValues = me.updateDetailId(me.formFieldValues, false);
						me.save(me);
					} else {
						return;
					}
				}
			}

		});
	},
	onDeleteBtnClick : function(btn) {
		this.currentForm = this.lookupReference(this.getView().formReference);
		this.currentGrid = this.lookupReference(this.getView().gridReference);
		var selectedRecord = this.currentForm.form._record.data;		
		selectedRecord.updateDatetime = null;
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
		
	},			
	deleteFormDetails : function(currentGrid, currentForm, formFieldValues) {
		if (!currentForm.isValid()) {
			return;
		}
		formFieldValues.deleted = 1;
		this.showConfirmation('Are you sure you want to delete this row?', 'Confirm', Helper.DELETE_OPERATION, currentGrid, currentForm, formFieldValues, true);

	},
	save : function(controller) {
		var me = controller;
		if (me.currentForm.isValid()) {
			
			// update the record
			if (me.formFieldValues.projectBatchFeeId != null && me.formFieldValues.projectBatchFeeId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, true,true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, me.formFieldValues, false,true);
			}
			// clear the effective combo
			me.lookupReference('effectiveDateList').getStore().removeAll();
		}
	},
	
	updateDetailId : function(formValues, isNewRecordUnderSameprojectBatchFeeId) {
		if (isNewRecordUnderSameprojectBatchFeeId) {
			
			formValues.projectBatchFeeId=null;
		}
		return formValues;
	},
	
	onClearBtnClick : function() {
		var me = this;
		me.formFieldValues = '';
		me.projectBatchFeeId = null;
		me.currentEffectiveDate = null;
		// Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('projectBatchFeeForm'))[0];
		// Searching the duplicate button
		var duplicateBtn = Ext.ComponentQuery.query('button[text="Duplicate"]', me.lookupReference('projectBatchFeeForm'))[0];

		if (deleteBtn) {
			// enabling delete button
			deleteBtn.setDisabled(true);
		}
		if (duplicateBtn) {
			// enabling duplicate button
			duplicateBtn.setDisabled(true);
		}
		
		me.lookupReference('effectiveDateList').getStore().removeAll();
		me.lookupReference('projectBatchFeeForm').reset();
	},	
	
	
	isProjectBatchFeeValid : function() {
		var me = this;
		if (me.lookupReference('txtRate').getValue() == null) {
			Helper.showMessage('Error', "You must enter a Rate", null, Ext.MessageBox.INFO);
			return false;
		}
		return true;
	},

	setTrackingKeys : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if (trackingKeyRecord != undefined) {
			if (trackingKeyRecord.setName.toUpperCase() != 'NONE') {
				if (trackingKeyRecord.tk1Allow == 1) {
					if (trackingKeyRecord.tk1Req != null && trackingKeyRecord.tk1Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk1Name)) {
						me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
					} else {
						me.lookupReference('tk1Name').setFieldLabel(trackingKeyRecord.tk1Name);
					}
					me.lookupReference('tk1Column').setText(trackingKeyRecord.tk1Name);
					me.lookupReference('tk1Name').show();
					me.lookupReference('tk1Column').show();
				} else {
					me.lookupReference('tk1Name').hide();
					me.lookupReference('tk1Column').hide();
				}
				if (trackingKeyRecord.tk2Allow == 1) {
					if (trackingKeyRecord.tk2Req != null && trackingKeyRecord.tk2Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk2Name)) {
						me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name);
					} else {
						me.lookupReference('tk2Name').setFieldLabel(trackingKeyRecord.tk2Name);
					}
					me.lookupReference('tk2Column').setText(trackingKeyRecord.tk2Name);
					me.lookupReference('tk2Name').show();
					me.lookupReference('tk2Column').show();
				} else {
					me.lookupReference('tk2Name').hide();
					me.lookupReference('tk2Column').hide();
				}
				if (trackingKeyRecord.tk3Allow == 1) {
					if (trackingKeyRecord.tk3Req != null && trackingKeyRecord.tk3Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk3Name)) {
						me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name);
					} else {
						me.lookupReference('tk3Name').setFieldLabel(trackingKeyRecord.tk3Name);
					}
					me.lookupReference('tk3Column').setText(trackingKeyRecord.tk3Name);
					me.lookupReference('tk3Name').show();
					me.lookupReference('tk3Column').show();
				} else {
					me.lookupReference('tk3Name').hide();
					me.lookupReference('tk3Column').hide();
				}
				if (trackingKeyRecord.tk4Allow == 1) {
					if (trackingKeyRecord.tk4Req != null && trackingKeyRecord.tk4Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk4Name)) {
						me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name);
					} else {
						me.lookupReference('tk4Name').setFieldLabel(trackingKeyRecord.tk4Name);
					}
					me.lookupReference('tk4Column').setText(trackingKeyRecord.tk4Name);
					me.lookupReference('tk4Name').show();
					me.lookupReference('tk4Column').show();
				} else {
					me.lookupReference('tk4Name').hide();
					me.lookupReference('tk4Column').hide();
				}
				if (trackingKeyRecord.tk5Allow == 1) {
					if (trackingKeyRecord.tk5Req != null && trackingKeyRecord.tk5Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk5Name)) {
						me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name);
					} else {
						me.lookupReference('tk5Name').setFieldLabel(trackingKeyRecord.tk5Name);
					}
					me.lookupReference('tk5Column').setText(trackingKeyRecord.tk5Name);
					me.lookupReference('tk5Name').show();
					me.lookupReference('tk5Column').show();
				} else {
					me.lookupReference('tk5Name').hide();
					me.lookupReference('tk5Column').hide();
				}
				if (trackingKeyRecord.tk6Allow == 1) {
					if (trackingKeyRecord.tk6Req != null && trackingKeyRecord.tk6Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk6Name)) {
						me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name);
					} else {
						me.lookupReference('tk6Name').setFieldLabel(trackingKeyRecord.tk6Name);
					}
					me.lookupReference('tk6Column').setText(trackingKeyRecord.tk6Name);
					me.lookupReference('tk6Name').show();
					me.lookupReference('tk6Column').show();
				} else {
					me.lookupReference('tk6Name').hide();
					me.lookupReference('tk6Column').hide();
				}
				if (trackingKeyRecord.tk7Allow == 1) {
					if (trackingKeyRecord.tk7Req != null && trackingKeyRecord.tk7Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk7Name)) {
						me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name);
					} else {
						me.lookupReference('tk7Name').setFieldLabel(trackingKeyRecord.tk7Name);
					}
					me.lookupReference('tk7Column').setText(trackingKeyRecord.tk7Name);
					me.lookupReference('tk7Name').show();
					me.lookupReference('tk7Column').show();
				} else {
					me.lookupReference('tk7Name').hide();
					me.lookupReference('tk7Column').hide();
				}
				if (trackingKeyRecord.tk8Allow == 1) {
					if (trackingKeyRecord.tk8Req != null && trackingKeyRecord.tk8Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk8Name)) {
						me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name);
					} else {
						me.lookupReference('tk8Name').setFieldLabel(trackingKeyRecord.tk8Name);
					}
					me.lookupReference('tk8Column').setText(trackingKeyRecord.tk8Name);
					me.lookupReference('tk8Name').show();
					me.lookupReference('tk8Column').show();
				} else {
					me.lookupReference('tk8Name').hide();
					me.lookupReference('tk8Column').hide();
				}
				if (trackingKeyRecord.tk9Allow == 1) {
					if (trackingKeyRecord.tk9Req != null && trackingKeyRecord.tk9Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk9Name)) {
						me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name);
					} else {
						me.lookupReference('tk9Name').setFieldLabel(trackingKeyRecord.tk9Name);
					}
					me.lookupReference('tk9Column').setText(trackingKeyRecord.tk9Name);
					me.lookupReference('tk9Name').show();
					me.lookupReference('tk9Column').show();
				} else {
					me.lookupReference('tk9Name').hide();
					me.lookupReference('tk9Column').hide();
				}
				if (trackingKeyRecord.tk10Allow == 1) {
					if (trackingKeyRecord.tk10Req != null && trackingKeyRecord.tk10Req == 1 && !Ext.isEmpty(trackingKeyRecord.tk10Name)) {
						me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name);
					} else {
						me.lookupReference('tk10Name').setFieldLabel(trackingKeyRecord.tk10Name);
					}
					me.lookupReference('tk10Column').setText(trackingKeyRecord.tk10Name);
					me.lookupReference('tk10Name').show();
					me.lookupReference('tk10Column').show();
				} else {
					me.lookupReference('tk10Name').hide();
					me.lookupReference('tk10Column').hide();
				}
			} else {
				if (me.lookupReference('trackingKeysFieldSet1')) {
					me.lookupReference('trackingKeysFieldSet1').hide();
				}
				if (me.lookupReference('trackingKeysFieldSet2')) {
					me.lookupReference('trackingKeysFieldSet2').hide();
				}
			}

		}
		

	},
	onProjectBtachFeeTypeComboSelect : function(cmb, record, eOpts) {
		var me =this;
		// Getting the current form object
		me.currentForm = me.lookupReference(me.getView().formReference);
		var list = cmb.valueCollection.items;
		if(list[0] != undefined){
		me.currentForm=me.lookupReference('isTechFee').setValue(list[0].data.isTechFee);
		me.currentForm=me.lookupReference('techFeeRate').setValue(list[0].data.techFeeRate);
		}		
	}
	
});
