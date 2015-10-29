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
			
			//load roles list based upon user
			this.getRoleList(selectedRecord.get('securityUserId'));
			/*var rolesListStore = this.getStore('assignedRoleListBasedUponUser');
			rolesListStore.getProxy().setExtraParams({
				securityUserId : selectedRecord.get('securityUserId')
			});
			rolesListStore.load(function(store,records,success){
				if(success) {
					Ext.MessageBox.hide();
					if(rolesListStore.getCount() > 0 ) {
						  var grid = me.lookupReference('userRolesGrid');
				          var view = grid.getView();
				          var selModel = grid.getSelectionModel();
				            recordsToSelect = Ext.Array.filter(records, function (record) { return (record.data.securityUserRoleId == 1) ? true : false; });
				                if (view.viewReady) {
				                	selModel.select(recordsToSelect);
				                } else {
				                    view.on("viewready", function () { selModel.select(recordsToSelect); });
				        }
					}
				} else {
					Ext.MessageBox.hide();
				}
			});*/
		}
	},
	
	getRoleList : function(securityUserId){
		var me =  this ;
		var rolesListStore = this.getStore('assignedRoleListBasedUponUser');
		rolesListStore.getProxy().setExtraParams({
			securityUserId : securityUserId
		});
		rolesListStore.load(function(store,records,success){
			if(success) {
				Ext.MessageBox.hide();
				if(rolesListStore.getCount() > 0 ) {
					  var grid = me.lookupReference('userRolesGrid');
			          var view = grid.getView();
			          var selModel = grid.getSelectionModel();
			            recordsToSelect = Ext.Array.filter(records, function (record) { return (record.data.securityUserRoleId == 1) ? true : false; });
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
	
	showClientUsersOnly : function(checkBoxField, newValue, oldValue, eOpts){
		if(checkBoxField.getValue()) {
			this.getUserList(1);
		} else {
			this.getUserList(0);
		}
	},
	
	//overriding save/update functionality
	onSaveBtnClick : function(btn) {
		debugger;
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
		}
	},
	
	onRoleSelect : function(rowModel, record, index, eOpts){
		debugger;
		record.set('deleted', 0) ;
		var roleStore = this.getStore('assignedRoleListBasedUponUser');
		if(roleStore.getCount() > 0){
			roleStore.removeAt(index);
			roleStore.insert(index, record);
		}
	},
	
	onRoleDeselect : function(rowModel , record, index, eOpts){
		debugger;
		record.set('deleted' , 1);
		var roleStore = this.getStore('assignedRoleListBasedUponUser');
		if(roleStore.getCount() > 0){
			roleStore.removeAt(index);
			roleStore.insert(index, record);
		}
	},
	
	prepareRequestObject : function(){
		debugger;
		var me = this;	
		var headerClientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		this.currentForm = this.lookupReference('usersForm');
		this.currentGrid = this.lookupReference('usersGrid');
		var rolesGrid = this.lookupReference('userRolesGrid');
		var formValues = this.currentForm.getValues();
		formValues.clientId = (this.lookupReference('cbIsAttachToClient').getValue() == 1 ) ? headerClientCombo.getValue() : null; 
		formValues.projectId = (this.lookupReference('lockToProjectCheckBox').getValue() == 1) ? headerProjectCombo.getValue() : null;
		var userRolesMappingList = [];
		var modifiedRecords = rolesGrid.getStore().getModifiedRecords();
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
