/**
 * Security - Role Detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.security.roles.RolesController', {
		extend : 'Ext.app.ViewController',
		/*
		 * this mixin provides the save/delete/update/clear/refresh functionality on
		 * respective button click
		 */
		mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
		alias : 'controller.security-roles-viewctrl',
		
		previousSelectedSecurables : null,
		// On Grid Data selection populate detail form
		onGridRecordSelect : function(view, selectedRecord, item, index, event) {
			if (selectedRecord != undefined) {
				Helper.showProgressWin('Loading...','Please wait...');
				var me =  this;
				//Getting the current form object
				this.currentForm = this.lookupReference('rolesForm');
				// load record in form
				this.currentForm.loadRecord(selectedRecord);
				// calling this mixin function to enable the toolbar
				// buttons like save/delete/duplicate
				this.enableButtonsOnRecordSelection(this.currentForm);
				//load roles list based upon user
				this.getSecurableList(selectedRecord.get('securityRoleId'));
			}
		},
		getSecurableList : function(securityRoleId){
			var me =  this ;
			this.lookupReference('roleSecurablesGrid').getStore().removeAll();
			var securableListStore = this.getStore('assignedPreviledgeListBasedUponRole');
			securableListStore.getProxy().setExtraParams({
				securityRoleId : securityRoleId
			});
			securableListStore.load(function(records,operation,success){
				if(success) {
					Ext.MessageBox.hide();
					if(securableListStore.getCount() > 0 ) {
						  var grid = me.lookupReference('roleSecurablesGrid');
				          var view = grid.getView();
				          var selModel = grid.getSelectionModel();
				          var recordsToSelect = Ext.Array.filter(records, function (record) { return (record.data.securableRoleId == 1) ? true : false; });
				            me.previousSelectedSecurables =  recordsToSelect;   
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
			var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', this.lookupReference('rolesForm'))[0];
			if (deleteBtn) {
				//enabling delete button
				deleteBtn.setDisabled(true);
			}
			this.lookupReference('rolesForm').reset();
			//load all roles list
			this.getSecurableList(null);
		},
		
		// Refreshing the grid data
		onRefreshBtnClick : function(btn) {
			this.reloadGrid(this.lookupReference('rolesGrid'),	this.lookupReference('rolesForm'));
			this.getSecurableList(null);
		},
		//overriding save/update functionality
		onSaveBtnClick : function(btn) {
			this.currentForm = this.lookupReference('rolesForm');
			this.currentGrid = this.lookupReference('rolesGrid');
			var formFieldValues = this.prepareRequestObject();
			//Mixin - function to save the form
			if(this.currentForm.isValid()){
				if (formFieldValues.securityRoleId != null && formFieldValues.securityRoleId != '') { // update the record
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
				} else { // new record saving
					this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
				}
				//load all roles list
				this.getSecurableList(null);
			}
		},
		
		// Deleting the form
		onDeleteBtnClick : function(btn) {
			this.currentForm = this.lookupReference('rolesForm');
			this.currentGrid = this.lookupReference('rolesGrid');
			var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
			selectedRecord.updateDatetime = null;
			this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
			this.getSecurableList(null);
		},

		
		prepareRequestObject : function(){
			var me = this;
			this.currentForm = this.lookupReference('rolesForm');
			this.currentGrid = this.lookupReference('rolesGrid');
			var securablesGrid = this.lookupReference('roleSecurablesGrid');
			var formValues = this.currentForm.getValues();
			
			var currentSelectedSecurables = securablesGrid.getSelectionModel().getSelection();
			for(var i= 0 ; i < currentSelectedSecurables.length; i++) {
				for(var j = 0 ; j < me.previousSelectedSecurables.length ; j++){
					if(currentSelectedSecurables[i].get('securableId') == me.previousSelectedSecurables[j].get('securableId')) {
						me.previousSelectedSecurables.pop(me.previousSelectedSecurables[j]);
						j=0;
					}
				}
			}
			
			for(var j = 0 ; j < me.previousSelectedSecurables.length ; j++) {
					me.previousSelectedSecurables[j].set('deleted',1);
					currentSelectedSecurables.push(me.previousSelectedSecurables[j]);
			}
			
			var roleSecurablesMappingList = [];
			var modifiedRecords = currentSelectedSecurables;
			var modifiedRecordObject = {};
			for(var i = 0 ; i < modifiedRecords.length ; i++){
				modifiedRecordObject = {
						securableId : modifiedRecords[i].get('securableId'),
						securityRoleId : modifiedRecords[i].get('securityRoleId'),
						securableRoleId : modifiedRecords[i].get('securableRoleId'),
						deleted : modifiedRecords[i].get('deleted'),
						updateUser : Helper.getLoginUserId(),
						updateCount : modifiedRecords[i].get('updateCount')
				};
				roleSecurablesMappingList.push(modifiedRecordObject);
			}
			formValues.roleSecurablesMappingDtoList = roleSecurablesMappingList;
			return formValues;
		}
});
