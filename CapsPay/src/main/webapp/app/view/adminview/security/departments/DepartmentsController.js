/**
 * view controller of security's Departments detail view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.security.departments.DepartmentsController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.security-departments-viewctrl',
		
	loadSupervisorList : function(securityUserId) {
		var me = this;
		var supervisorListStore = me.getStore('supervisorComboList');
		supervisorListStore.getProxy().setExtraParams({
			'securityUserId' : securityUserId
		});
		supervisorListStore.load();
	},
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.currentForm = me.lookupReference('departmentsForm');
			var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			if (selectedRecord.get('securityUserId') > 0) {
				me.loadSupervisorList(selectedRecord.get('securityUserId'));
			}
			me.currentForm.loadRecord(selectedRecord);
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.loadSupervisorList(null);
		me.reloadGrid(me.lookupReference('departmentsGrid'), me.lookupReference('departmentsForm'));
	},
	
	onClearBtnClick : function(btn) {
		var me = this;
		me.loadSupervisorList(null);
		me.resetFormFields(me.lookupReference('departmentsForm'));
	},
	
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('departmentsForm');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.securityUserName = me.lookupReference('securityUserCmb').getRawValue();
		formFieldValues.supervisorUserName = me.lookupReference('supervisorCmb').getRawValue();
		formFieldValues.titleName = me.lookupReference('titleCmb').getRawValue();
		formFieldValues.userId = Helper.getLoginData().userId;
		if (me.currentForm.isValid() && me.isValidContent()) {
			if (formFieldValues.securityDepartmentId != null && formFieldValues.securityDepartmentId != '') { // update the record
				me.saveFormDetails(me.lookupReference('departmentsGrid'), me.currentForm, formFieldValues, true, true);
			} else { // new record saving
				me.saveFormDetails(me.lookupReference('departmentsGrid'), me.currentForm, formFieldValues, false, true);
			}
		}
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
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									}
								} else {
									me.loadSupervisorList(null);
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
	},
	
	isValidContent : function() {
		var me = this;
		var securityUserId = me.lookupReference('securityUserCmb');
		var gridListStore = me.lookupReference('departmentsGrid').getStore();
		var recordCount = gridListStore.getCount();
		for (var i = 0; i < recordCount; i++ ) {
			var record = gridListStore.data.items[i];
			if ((securityUserId.getValue() == record.get('securityUserId')) && (me.lookupReference('securityDepartmentId').getValue() != record.get('securityDepartmentId'))) {
				Helper.showMessage('Error', 'User Name ' + securityUserId.getRawValue() +' cannot have duplicate.', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	}
});
