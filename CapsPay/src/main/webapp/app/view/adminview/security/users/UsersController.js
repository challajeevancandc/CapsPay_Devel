/**
 * Security - User Detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.UsersController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.security-users-viewctrl',
	previousSelectedRoles : [],

	setDefaultOffice : function(store, records, success) {
		// setting the Office COMBO default value
		var me = this;
		var officeList = me.getStore('officeList');
		var officeRecord = officeList.findRecord('processCenterName', 'LA');
		if (officeRecord != null) {
			me.lookupReference('officeListCombo').setValue(officeRecord.get('officeId'));
		} else {
			me.lookupReference('officeListCombo').setValue('');
		}

	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...', 'Please wait...');
			// Getting the current form object
			me.currentForm = me.lookupReference('usersForm');
			var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling me mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			if (selectedRecord.get('clientId') != 0) {
				me.lookupReference('cbIsAttachToClient').setValue(true);
				me.lookupReference('cbIsAttachToClient').enable();
				me.lookupReference('refClientId').setValue(selectedRecord.get('clientId'));
				me.lookupReference('refClient').setValue(selectedRecord.get('clientName'));
			} else {
				/* me.lookupReference('cbIsAttachToClient').disable(); */
				me.lookupReference('cbIsAttachToClient').setValue(false);
			}

			if (selectedRecord.get('projectId') != 0) {
				me.lookupReference('lockToProjectCheckBox').setValue(true);
				me.lookupReference('lockToProjectCheckBox').enable();
				me.lookupReference('projectNameDisplayField').setValue(selectedRecord.get('projectName'));
				me.lookupReference('refProjectId').setValue(selectedRecord.get('projectId'));
				me.lookupReference('refClient').setValue(selectedRecord.get('clientName'));
				me.lookupReference('refClientId').setValue(selectedRecord.get('clientId'));
			} else {
				me.lookupReference('lockToProjectCheckBox').disable();
				me.lookupReference('lockToProjectCheckBox').setValue(false);
				if (selectedRecord.get('clientId') != 0 && projectCmb.getValue() != null) {
					me.lookupReference('lockToProjectCheckBox').enable();
				}
			}
			
			if(window.isExternal == 0) {
				var resetBtn = Ext.ComponentQuery.query('button[text="Reset Password"]', me.getView())[0];
				if(selectedRecord.get('clientId') != 0){
					if (resetBtn != undefined) {
						resetBtn.enable();
					}
				} else {
					if (resetBtn != undefined) {
						resetBtn.disable();
					}
				}
			}

			// load roles list based upon user
			me.getRoleList(selectedRecord.get('securityUserId'));
		}
	},

	getRoleList : function(securityUserId) {
		var me = this;
		me.lookupReference('userRolesGrid').getStore().removeAll();
		var rolesListStore = me.getStore('assignedRoleListBasedUponUser');
		rolesListStore.getProxy().setExtraParams({
			securityUserId : securityUserId
		});
		rolesListStore.load(function(records, operation, success) {
			if (success) {
				Ext.MessageBox.hide();
				if (rolesListStore.getCount() > 0) {
					var grid = me.lookupReference('userRolesGrid');
					var view = grid.getView();
					var selModel = grid.getSelectionModel();
					var recordsToSelect = Ext.Array.filter(records, function(record) {
						return (record.data.isChecked == 1) ? true : false;
					});
					me.previousSelectedRoles = recordsToSelect;
					if (view.viewReady) {
						selModel.select(recordsToSelect);
					} else {
						view.on("viewready", function() {
							selModel.select(recordsToSelect);
						});
					}
				}
			} else {
				Ext.MessageBox.hide();
			}
		});
	},

	onClearBtnClick : function() {
		var me = this;
		// Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.lookupReference('usersForm'))[0];
		if (deleteBtn) {
			// enabling delete button
			deleteBtn.setDisabled(true);
		}
		me.lookupReference('usersForm').reset();
		me.clientRenderer();
		me.setDefaultOffice();
		// load all roles list
		me.getRoleList(null);
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		/*
		 * // code to clear filters and store reload me.lookupReference('usersGrid').getStore().clearFilter(); me.lookupReference('usersForm').reset();
		 */
		me.reloadGrid(me.lookupReference('usersGrid'), me.lookupReference('usersForm'));
		me.clientRenderer();
		me.getRoleList(null);
	},

	showClientUsersOnly : function(checkBoxField, newValue, oldValue, eOpts) {
		var me = this;
		if (checkBoxField.getValue()) {
			me.getUserList(1);
		} else {
			me.getUserList(0);
		}
	},

	// overriding save/update functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.saveUserDetails(0);
	},

	saveUserDetails : function(isResetPassword) {
		var me = this;
		me.currentForm = me.lookupReference('usersForm');
		me.currentGrid = me.lookupReference('usersGrid');
		var formFieldValues = me.prepareRequestObject(isResetPassword);
		// Mixin - function to save the form
		if (me.currentForm.isValid()) {
			if (formFieldValues.securityUserId != null && formFieldValues.securityUserId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	// Deleting the form
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('usersForm');
		me.currentGrid = me.lookupReference('usersGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		delete selectedRecord.eorId;
		delete selectedRecord.clientType;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
		// me.getRoleList(null);
	},

	/* function is called to save/delete/update/duplicate the form */
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000, // 120 seconds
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
									me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									me.getRoleList(null);
									me.setDefaultOffice();
								}
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);

				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	prepareRequestObject : function(isResetPassword) {
		var me = this;
		var headerClientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		me.currentForm = me.lookupReference('usersForm');
		me.currentGrid = me.lookupReference('usersGrid');
		var rolesGrid = me.lookupReference('userRolesGrid');
		var formValues = me.currentForm.getValues();
		if (formValues.clientId == '0') {
			formValues.clientId = (me.lookupReference('cbIsAttachToClient').getValue() == 1) ? headerClientCombo.getValue() : null;
		}
		if (formValues.projectId == '0') {
			formValues.projectId = (me.lookupReference('lockToProjectCheckBox').getValue() == 1) ? headerProjectCombo.getValue() : null;
		}
		formValues.clientName = me.lookupReference('refClient').getValue();
		formValues.projectName = me.lookupReference('projectNameDisplayField').getValue();
		formValues.isResetPassword = isResetPassword;
		formValues.isOktaExternal = window.isExternal; 
		var currentSelectedRoles = rolesGrid.getSelectionModel().getSelection();
		var currentSelectedRolesCount = currentSelectedRoles.length;
		for (var i = 0; i < currentSelectedRoles.length; ) {
			var deleteItem = false;
			for (var j = 0; j < me.previousSelectedRoles.length; j++ ) {
				if (currentSelectedRoles[i].get('securityUserRoleId') == me.previousSelectedRoles[j].get('securityUserRoleId')) {
					me.previousSelectedRoles.splice(j, 1);
					currentSelectedRoles.splice(i, 1);
					deleteItem = true;
					break;
				} else {
					me.previousSelectedRoles[j].set('deleted', 1);
				}
			}
			if (deleteItem) {
				i = 0;
			} else {
				i++;
			}
		}

		// if no selection then update delete field
		if (currentSelectedRolesCount == 0) {
			for (var j = 0; j < me.previousSelectedRoles.length; j++ ) {
				me.previousSelectedRoles[j].set('deleted', 1);
				currentSelectedRoles.push(me.previousSelectedRoles[j]);
			}
		} else {
			if (me.previousSelectedRoles.length > 0) {
				for (var j = 0; j < me.previousSelectedRoles.length; j++ ) {
					me.previousSelectedRoles[j].deleted=1;   
					currentSelectedRoles.push(me.previousSelectedRoles[j]);
				}
			}
		}

		var userRolesMappingList = [];
		var modifiedRecords = currentSelectedRoles;

		var modifiedRecordObject = {};
		var deleted = 0;
		for (var i = 0; i < modifiedRecords.length; i++ ) {
			if(modifiedRecords[i].deleted){
				deleted = modifiedRecords[i].deleted;
			} else {
				deleted = 0;
			}
			modifiedRecordObject = {
				securityUserRoleId : modifiedRecords[i].get('securityUserRoleId'),
				securityUserId : modifiedRecords[i].get('securityUserId'),
				securityRoleId : modifiedRecords[i].get('securityRoleId'),
				deleted : deleted,
				updateUser : Helper.getLoginUserId(),
				updateCount : modifiedRecords[i].get('updateCount')
			};
			userRolesMappingList.push(modifiedRecordObject);
		}
		formValues.userRolesMappingDtoList = userRolesMappingList;
		return formValues;
	},

	getUserList : function(isClientUser) {
		var me = this;
		var usersListStore = me.getStore('userList');
		usersListStore.getProxy().setExtraParams({
			isShowClientUser : isClientUser
		});
		usersListStore.load();
	},
	clientRenderer : function() {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		if (clientCmb.getValue() != null) {
			me.lookupReference('cbIsAttachToClient').setDisabled(false);
		} else {
			me.lookupReference('cbIsAttachToClient').setDisabled(true);
		}
		
		if(window.isExternal == 0) {
			var resetBtn = Ext.ComponentQuery.query('button[text="Reset Password"]', me.getView())[0];
			if (resetBtn != undefined) {
				resetBtn.disable();
			}
		}
	},
	onClientChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		if (newValue) {
			me.lookupReference('refClient').setValue(clientCmb.getRawValue());
			me.lookupReference('refClientId').setValue(clientCmb.getValue());
			if (projectCmb.getValue() != null) {
				me.lookupReference('lockToProjectCheckBox').setDisabled(false);
			}
		} else {
			me.lookupReference('refClient').setValue('');
			me.lookupReference('refClientId').setValue('0');
			me.lookupReference('lockToProjectCheckBox').setDisabled(true);
			me.lookupReference('lockToProjectCheckBox').setValue(false);
		}
	},
	onProjectChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		if (newValue) {
			me.lookupReference('projectNameDisplayField').setValue(projectCmb.getRawValue());
			me.lookupReference('refProjectId').setValue(projectCmb.getValue());
			me.lookupReference('refClient').setValue(clientCmb.getRawValue());
			me.lookupReference('refClientId').setValue(clientCmb.getValue());
		} else {
			me.lookupReference('projectNameDisplayField').setValue('');
			me.lookupReference('refProjectId').setValue('0');
		}
	},

	onResetPasswordBtnClick : function(btn) {
		// reset password code willcome here
		var me = this;
		me.currentForm = me.lookupReference('usersForm');
		if (me.currentForm.isValid()) {
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to reset the password for this user?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						// Showing the progress bar
						me.showProgressWindow('Updating, please wait...', 'Updating...');
						// submiting the record
						me.saveUserDetails(1);
					} else {
						return;
					}
				}

			});
		}
	}
});
