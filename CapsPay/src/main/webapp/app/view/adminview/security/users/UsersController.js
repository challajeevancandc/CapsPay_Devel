/**
 * Security - User Detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.users.UsersController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.security-users-viewctrl',
	previousSelectedRoles : null,
	currentSelectedRoles : null,
	
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			//Getting the current form object
			this.currentForm = this.lookupReference('usersForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.enableButtonsOnRecordSelection(this.currentForm);
			if(selectedRecord.get('clientId') != '' && selectedRecord.get('clientId') != null){
				this.lookupReference('refClient').setValue(selectedRecord.get('clientName'));
				this.lookupReference('cbIsAttachToClient').setValue(true);
				this.lookupReference('cbIsAttachToClient').enable();
			} else {
				this.lookupReference('cbIsAttachToClient').disable();
				this.lookupReference('cbIsAttachToClient').setValue(false);
			}
			
			if(selectedRecord.get('projectId') != '' && selectedRecord.get('projectId') != null){
				this.lookupReference('projectNameDisplayField').setValue(selectedRecord.get('projectName'));
				this.lookupReference('lockToProjectCheckBox').setValue(true);
				this.lookupReference('lockToProjectCheckBox').enable();
			} else {
				this.lookupReference('lockToProjectCheckBox').disable();
				this.lookupReference('lockToProjectCheckBox').setValue(false);
			}
			
			//load roles list based upon user
			this.getRoleList(selectedRecord.get('securityUserId'));
		}
	},
	
	getRoleList : function(securityUserId){
		var me =  this ;
		this.lookupReference('userRolesGrid').getStore().removeAll();
		var rolesListStore = this.getStore('assignedRoleListBasedUponUser');
		rolesListStore.getProxy().setExtraParams({
			securityUserId : securityUserId
		});
		rolesListStore.load(function(records,operation,success){
			if(success) {
				Ext.MessageBox.hide();
				if(rolesListStore.getCount() > 0 ) {
					  var grid = me.lookupReference('userRolesGrid');
			          var view = grid.getView();
			          var selModel = grid.getSelectionModel();
			          var recordsToSelect = Ext.Array.filter(records, function (record) { return (record.data.isChecked == 1) ? true : false; });
			          me.previousSelectedRoles =  recordsToSelect;    
			          if (view.viewReady) {
			                	selModel.select(recordsToSelect);
			                } else {
			                    view.on("viewready", function () { selModel.select(recordsToSelect); });
			        }
				}
			} else {
				Ext.MessageBox.hide();
			}
		});
	},
	
	onClearBtnClick : function(){
		//Searching the delete button
		var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('usersForm'))[0];
		if (deleteBtn) {
			//enabling delete button
			deleteBtn.setDisabled(true);
		}
		this.lookupReference('usersForm').reset();
		//load all roles list
		this.getRoleList(null);
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		this.reloadGrid(this.lookupReference('usersGrid'),	this.lookupReference('usersForm'));
		this.getRoleList(null);
	},
	
	showClientUsersOnly : function(checkBoxField, newValue, oldValue, eOpts){
		if(checkBoxField.getValue()) {
			this.getUserList(1);
		} else {
			this.getUserList(0);
		}
	},
	
	//overriding save/update functionality
	onSaveBtnClick : function(btn) {
		this.currentForm = this.lookupReference('usersForm');
		this.currentGrid = this.lookupReference('usersGrid');
		var formFieldValues = this.prepareRequestObject();
		//Mixin - function to save the form
		if(this.currentForm.isValid()){
			if (formFieldValues.securityUserId != null && formFieldValues.securityUserId != '') { // update the record
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
			// get all roles list after save/update
//			this.getRoleList(null);
		}
	},
	
	// Deleting the form
	onDeleteBtnClick : function(btn) {
		this.currentForm = this.lookupReference('usersForm');
		this.currentGrid = this.lookupReference('usersGrid');
		var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
		this.getRoleList(null);
	},
			
	prepareRequestObject : function(){
		var me = this;	
		var headerClientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		this.currentForm = this.lookupReference('usersForm');
		this.currentGrid = this.lookupReference('usersGrid');
		var rolesGrid = this.lookupReference('userRolesGrid');
		var formValues = this.currentForm.getValues();
		formValues.clientId = (this.lookupReference('cbIsAttachToClient').getValue() == 1 ) ? headerClientCombo.getValue() : null; 
		formValues.projectId = (this.lookupReference('lockToProjectCheckBox').getValue() == 1) ? headerProjectCombo.getValue() : null;
		
		var currentSelectedRoles = rolesGrid.getSelectionModel().getSelection();
		if (me.previousSelectedRoles) {
			for(var i= 0 ; i < currentSelectedRoles.length; i++) {
				for(var j = 0 ; j < me.previousSelectedRoles.length ; j++){
					if(currentSelectedRoles[i].get('securityUserRoleId') == me.previousSelectedRoles[j].get('securityUserRoleId')) {
						me.previousSelectedRoles.pop(me.previousSelectedRoles[j]);
						currentSelectedRoles.pop(currentSelectedRoles[i]);
						j=0;
						i=0;
						break;
					}
				}
				
				//i= 0;
			}
			for(var j = 0 ; j < me.previousSelectedRoles.length ; j++) {
				me.previousSelectedRoles[j].set('deleted',1);
				currentSelectedRoles.push(me.previousSelectedRoles[j]);
			}
		}
		
		var userRolesMappingList = [];
		var modifiedRecords = currentSelectedRoles;
		
		var modifiedRecordObject = {};
		for(var i = 0 ; i < modifiedRecords.length ; i++){
			modifiedRecordObject = {
					securityUserRoleId : modifiedRecords[i].get('securityUserRoleId'),
					securityUserId : modifiedRecords[i].get('securityUserId'),
					securityRoleId : modifiedRecords[i].get('securityRoleId'),
					deleted : modifiedRecords[i].get('deleted'),
					updateUser : Helper.getLoginUserId(),
					updateCount : modifiedRecords[i].get('updateCount')
			};
			userRolesMappingList.push(modifiedRecordObject);
		}
		formValues.userRolesMappingDtoList = userRolesMappingList;
		return formValues;
	},
	
	getUserList : function(isClientUser){
		var usersListStore = this.getStore('userList');
		usersListStore.getProxy().setExtraParams({
			isShowClientUser : isClientUser
		});
		usersListStore.load();
	},
	
	onClientChecked : function(checkbox, newValue, oldValue, eOpts) {
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		if (newValue) {
			this.lookupReference('refClient').setValue(clientCmb.getRawValue());
		} else {
			this.lookupReference('refClient').setValue("");
		}

	},

	onResetPasswordBtnClick : function(btn) {
		// reset password code willcome here
	}
});
