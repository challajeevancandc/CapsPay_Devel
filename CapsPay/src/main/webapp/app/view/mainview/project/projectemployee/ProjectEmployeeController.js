/**
 * Main's project - Project Employees view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployee-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	requires : ['CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindow', 'CapsPay.view.mainview.project.projectemployee.ExpenseWindow'],
	
	onProjectEmployeeViewRender : function() {
    	var me = this;
    	var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var store = me.getStore('projectEmployeesList');
		// load project combo based on client selection header combo
		if (projectCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			store.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'projectEmployeeId' : 0
			});
			store.load();
		}
    },
    onContractSelect : function(cmb, rec, eOpts) {
    	var me = this;
		//clear dependent combo store
		me.clearComboStore(true, true, true);
		var contractNameCmb = this.lookupReference('contractNameCmb');
		var unionLocalStore = this.getStore('contractUnionComboListByContractId');
		if (contractNameCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			unionLocalStore.getProxy().setExtraParams({
				'contractId' : contractNameCmb.getValue()
			});
			unionLocalStore.load(function(records,operation,success){
				if(success){
					if(unionLocalStore.getCount() == 1){
						var selectedRecord = unionLocalStore.getAt(0);
						var unionCombo = me.lookupReference('contractUnoinLocalCmb');
						unionCombo.select(selectedRecord);
						unionCombo.fireEvent('select',unionCombo,selectedRecord);
					}
				}
			});
		}
	},
		
	onContractUnionLocalSelect : function(cmb, rec, eOpts) {
		var me = this;
		//clear dependent combo store
		me.clearComboStore(false, true, true);
		var contractUnionCmb = this.lookupReference('contractUnoinLocalCmb');
		var contractUnionScheduleStore = this.getStore('contractUnionScheduleComboListByUnionId');
		
		if (contractUnionCmb.getValue()) {
			// To populate Contract Union Schedule List based on UnionLocalId
			contractUnionScheduleStore.getProxy().setExtraParams({
				'contractUnionId' : contractUnionCmb.getValue()
			});
			contractUnionScheduleStore.load(function(records,operation,success){
				if(success){
					if(contractUnionScheduleStore.getCount() == 1){
						var selectedRecord = contractUnionScheduleStore.getAt(0);
						var scheduleCombo = me.lookupReference('contractUnoinScheduleCmb');
						scheduleCombo.select(selectedRecord);
						scheduleCombo.fireEvent('select',scheduleCombo,selectedRecord);
					}
				}
			});
		}
	},
	
	onContractUnionLocalScheduleSelect : function(cmb, rec,eOpts) {
		var me = this;
		me.clearComboStore(false, false, true);
		var contractUnionScheduleCmb = this.lookupReference('contractUnoinScheduleCmb');
		var contractUnionScheduleOccStore = this.getStore('contractUnionScheduleOccupationComboListByScheduleId');
		
		if (contractUnionScheduleCmb.getValue()) {
			// To populate Contract Union Schedule Occupation List based on scheduleId
			contractUnionScheduleOccStore.getProxy().setExtraParams({
				'contractUnionScheduleId' : contractUnionScheduleCmb.getValue()
			});
			contractUnionScheduleOccStore.load( function(records,operation,success){
				if(success){
					if(contractUnionScheduleOccStore.getCount() == 1){
						var selectedRecord = contractUnionScheduleOccStore.getAt(0);
						var occupationCombo = me.lookupReference('contractUnoinScheduleOccupationCmb');
						occupationCombo.select(selectedRecord);
						occupationCombo.fireEvent('select',occupationCombo,selectedRecord);
					}
				}
			});
		}
	},
	
	clearComboStore : function(isUnion, isSchedule, isOccCode) {
		var me = this;
		if(isUnion){
			var unionLocalStore = me.getStore('contractUnionComboListByContractId');
			unionLocalStore.removeAll();
			me.lookupReference('contractUnoinLocalCmb').clearValue();
		}
		if(isSchedule){
			var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
			contractUnionScheduleStore.removeAll();
			me.lookupReference('contractUnoinScheduleCmb').clearValue();
		}
		if(isOccCode){
			var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
			contractUnionScheduleOccStore.removeAll();
			me.lookupReference('contractUnoinScheduleOccupationCmb').clearValue();
		}
	},
	
    onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			this.currentForm = this.lookupReference('projectEmployeeForm');
			// load record in form
			this.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			this.loadDependentComboStore(selectedRecord);
			this.enableButtonsOnRecordSelection(this.currentForm);
			this.lookupReference('btnReimbursement').show();
			
			var clientEmpBtn = Ext.ComponentQuery.query('button[text="Client-Emp"]', this.getView())[0];
			
			if (clientEmpBtn != undefined) {
				clientEmpBtn.setDisabled(false);
			}
			
		}
	},
	
	loadDependentComboStore : function(selectedRecord){
		var me = this;
		var unionLocalStore = me.getStore('contractUnionComboListByContractId');
		if(selectedRecord.get('contractId')) {
		unionLocalStore.getProxy().setExtraParams({'contractId' : selectedRecord.get('contractId')});
		unionLocalStore.load(function(records,operation,success){
			if(success){
				if(selectedRecord.get('contractUnionId')){
					var contractUnionScheduleStore = me.getStore('contractUnionScheduleComboListByUnionId');
					contractUnionScheduleStore.getProxy().setExtraParams({'contractUnionId' : selectedRecord.get('contractUnionId')});
					contractUnionScheduleStore.load(function(records,operation,success){
						if(success){
							if(selectedRecord.get('contractUnionScheduleId')){
								var contractUnionScheduleOccStore = me.getStore('contractUnionScheduleOccupationComboListByScheduleId');
								contractUnionScheduleOccStore.getProxy().setExtraParams({'contractUnionScheduleId' : selectedRecord.get('contractUnionScheduleId')});
								contractUnionScheduleOccStore.load( function(records,operation,success){
									if(success){
										// load form data
										me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
										Ext.MessageBox.hide();
									}
								});
							
							} else {
								// load form data
								me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
								Ext.MessageBox.hide();
							}
						}
					});
				} else {
					// load form data
					me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
					Ext.MessageBox.hide();
				}
			}  
		});
		} else {
			// load form data
			me.lookupReference('projectEmployeeForm').loadRecord(selectedRecord);
			Ext.MessageBox.hide();
		}
	},
	onClearBtnClick : function(btn) {
		this.resetFormFields(this.lookupReference('projectEmployeeForm'));
		this.initViewModel();
		this.lookupReference('btnReimbursement').hide();
		
	},
	onRefreshBtnClick : function(btn) {
		this.reloadGrid(this.lookupReference('projectEmployeeGrid'), this.lookupReference('projectEmployeeForm'));
		this.initViewModel();
		this.lookupReference('btnReimbursement').hide();
	},
	
    onLookupEmployeeBtnClick : function(btn){
		//To Open the Employee search window
		var me = this ;
		var lookupEmployeeSearchWindow = Ext.create('CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindow');
		var lookupEmployeeSearchViewController = lookupEmployeeSearchWindow.getController();
		var txtLastName = me.lookupReference('txtLastName').getValue();
		var txtFirstName = me.lookupReference('txtFirstName').getValue();
		var txtSSN = me.lookupReference('txtSSN').getValue();
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		
		lookupEmployeeSearchViewController.lookupReference('txtLastName').setValue(me.lookupReference('txtLastName').getValue());
		lookupEmployeeSearchViewController.lookupReference('txtFirstName').setValue(me.lookupReference('txtFirstName').getValue());
		lookupEmployeeSearchViewController.lookupReference('txtSSN').setValue(me.lookupReference('txtSSN').getValue());
		var lookupEmployeeSearchStore = lookupEmployeeSearchViewController.getStore('lookupEmployeeSearchList');
		lookupEmployeeSearchStore.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue(),
			'projectId' : projectCmb.getValue(),
			'lastName' : txtLastName,
			'firstName' : txtFirstName,
			'ssn' : txtSSN
		});
		lookupEmployeeSearchStore.load(function(records,operation,success){
			if(success){
				if(lookupEmployeeSearchStore.getCount() == 1){
					var selectedRecord = lookupEmployeeSearchStore.getAt(0);
					me.lookupReference('txtLastName').setValue(selectedRecord.get('lastName'));
					me.lookupReference('txtFirstName').setValue(selectedRecord.get('firstName'));
					me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
					lookupEmployeeSearchWindow.destroy();
				}
			}
		});
//			}
//		}
    	// pass parent controller to pop up window
		lookupEmployeeSearchViewController.parentViewController = me;
	},	
    
    onReimbursementsBtnClick : function(btn){
		//To Open the Employee Expense search window
		var me = this ;
		var expenseWindow = Ext.create('CapsPay.view.mainview.project.projectemployee.ExpenseWindow');
		var expenseController = expenseWindow.getController();
		expenseController.lookupReference('txtProjectEmployeeId').setValue(me.lookupReference('txtProjectEmployeeId').getValue());
		var txtProjectEmployeeId = me.lookupReference('txtProjectEmployeeId').getValue();
		var expenseStore = expenseController.getStore('expenseWindowList');
		expenseStore.getProxy().setExtraParams({
			'projectEmployeeId' : txtProjectEmployeeId
		});
		expenseStore.load();
    	// pass parent controller to pop up window
		expenseController.parentViewController = me;
	},
	
    onClientEmpBtnClick : function(btn){
    	var me = this;
    	var txtLastName = me.lookupReference('txtLastName');
    	// get tabPanel object
		var tabPanel = Ext.ComponentQuery.query('#centerTabPanelItemId')[0];
    	if (txtLastName.getValue()) {
			// get the tabitem and remove it from tabpanel after eor change
			var clientEmployeeTab = Ext.ComponentQuery.query('client-clientemployee',tabPanel)[0];
			if (clientEmployeeTab != undefined) {
				tabPanel.remove(clientEmployeeTab);
			}
    		//Write code here for Client Emp
        	Helper.showScreen("Client Employees","Client Employees", "table-icon",'client-clientemployee',me, txtLastName.getValue());
    	}
	},
    
    onEOREmpBtnClick : function(btn) {
		var me = this;
		Helper.showScreen("EOR Employee ","EOR Employee ", "table-icon",'eor-eoremployee', me);
	},
	
	initViewModel : function(viewModel) {
		var clientEmpBtn = Ext.ComponentQuery.query('button[text="Client-Emp"]', this.getView())[0];
		if (clientEmpBtn != undefined) {
			clientEmpBtn.setDisabled(true);
		}
	}
});
