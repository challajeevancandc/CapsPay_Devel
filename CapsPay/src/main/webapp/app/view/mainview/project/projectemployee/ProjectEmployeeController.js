/**
 * Main's project - Project Employees view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployee-viewctrl',
	currentRowIndex : null,
	currentColIndex : null,
	modifiedRecords : [],
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	requires : ['CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindow', 'CapsPay.view.mainview.project.projectemployee.ExpenseWindow', 'CapsPay.model.project.ProjectEmployeeOccupation'],
	newRecordId: '',
	isNewRecord: false,
	
	onProjectEmployeeViewRender : function() {
    	var me = this;
    	me.setTrackingKeys();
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
		me.setFieldValue();
		var rowEditing = me.lookupReference('occupationListGrid').getPlugin('rowediting');
		rowEditing.cancelEdit();
		 // Create a model instance
//        var newOccupation = Ext.create('CapsPay.model.project.ProjectEmployeeOccupation', {
//        	projectEmployeeOccupationId : 0
//        });
        rowEditing.startEdit(0, 0);
        
//		this.setOTFields();
    },
    
	onGridEditorBeforeEdit : function(editor, ctx, eOpts) {
		this.lookupReference('addEmployeeBtn').setDisabled(true);
		this.currentRowIndex = ctx.rowIdx;
		this.currentColIndex = ctx.colIdx;
		//this.setOTFields();
//		var occupationColIdx = 2;
//		var combo = ctx.grid.columns[occupationColIdx].getEditor(ctx.record);
//		if (ctx.record.get('contractUnionScheduleOccupationId') === -1) {
//			combo.emptyText = 'Select a Occupation...';
//		}
	},
	
	onGridEditorEdit: function (editor, ctx, eOpts) {
//	    var occupationColIdx = 2;
//	    var combo = ctx.grid.columns[occupationColIdx].getEditor(ctx.record);
	    var occupationRecord = this.lookupReference('contractUnoinScheduleOccupationCmb').getSelectedRecord();
	    ctx.record.set('contractUnionScheduleOccupationId', occupationRecord.get('contractUnionScheduleOccupationId'));
	    ctx.record.set('deleted', 0);
	   // ctx.grid.getStore().sync();  // Force a post with the updated data.
	    this.isNewRecord = false;
		this.newRecordId = null;
		this.lookupReference('addEmployeeBtn').setDisabled(false);
	    this.lookupReference('removeEmployeeBtn').setDisabled(true);
	    //this.setOTFields();
	},

	onGridEditorCancelEdit: function (editor, ctx, eOpts) {
	    if (this.newRecordId && ctx.record.get('projectEmployeeOccupationId') === this.newRecordId && this.isNewRecord) {
	        ctx.grid.getStore().remove(ctx.record);
	        this.isNewRecord = false;
	        this.newRecordId = null;
	    }
	    this.lookupReference('addEmployeeBtn').setDisabled(false);
	},
	
	onGridSelect: function (rowModel, record, idx, eOpts) {
	    this.lookupReference('removeEmployeeBtn').setDisabled(false);
	},
	
	onGridDeselect: function (rowModel, record, idx, eOpts) {
	    this.lookupReference('removeEmployeeBtn').setDisabled(true);
	},
	
	addOccupationBtnClick : function() {
		var rowEditing = this.lookupReference('occupationListGrid').getPlugin('rowediting');
		rowEditing.cancelEdit();
		 // Create a model instance
        var newOccupation = Ext.create('CapsPay.model.project.ProjectEmployeeOccupation', {
//        	projectEmployeeOccupationId : null
        });
        this.isNewRecord = true;
        this.newRecordId = newOccupation.get('projectEmployeeOccupationId');
		var store = this.lookupReference('occupationListGrid').getStore();
		newOccupation.data.projectEmployeeOccupationId = 0;
        store.insert(store.getCount(), newOccupation);

        rowEditing.startEdit(store.getCount() - 1, 0);
        
        this.lookupReference('occupationListGrid').down('#removeEmployee').setDisabled(false);	
	},
	
	removeOccupationBtnClick : function(btn) {
		var me = this;
		var sm = me.lookupReference('occupationListGrid').getSelectionModel();
		var rowEditing = me.lookupReference('occupationListGrid').getPlugin('rowediting');
		rowEditing.cancelEdit();
		
		var store = me.lookupReference('occupationListGrid').getStore();
		
		var projectEmployeeOccupationId = sm.getSelection()[0].get('projectEmployeeOccupationId'); 
		if (store.count() > 1) {
			// add removed records to modified the arrays 
			if (projectEmployeeOccupationId != null && projectEmployeeOccupationId != 0) {
				me.modifiedRecords.push(sm.getSelection());
			}
	        store.remove(sm.getSelection());
	        if (store.count() == 1) {
	        	me.lookupReference('occupationListGrid').down('#removeEmployee').setDisabled(true);
			}
//	        if (store.getCount() > 0) {
//	            sm.select(0);
//	        }
		}
	},
	
	addOccupation : function() {
		var store = this.lookupReference('occupationListGrid').getStore();
		if (store.count() < 1) {
			this.addOccupationBtnClick();
		} else {
			this.occupationRowValidate();
		}
	},
	
	occupationRowValidate : function() {
		var me = this;
		var store = me.lookupReference('occupationListGrid').getStore();
        var gridRows = store.getCount();
//        var rowEditing = me.lookupReference('occupationListGrid').getPlugin('rowediting');
//        var selRow = 0;
        if (gridRows > 0) {
        	var i = 0;
        	var record = store.getAt(i);
        	if (store.getAt(i) != null) {
        		if (record.data.occupationCode == '') {
        			Helper.showMessage('Error','You must select occupation',null,Ext.MessageBox.ERROR);
        			return false;
        		}
        	}
        
        }
        
		/*var contractUnoinSchedule = this.lookupReference('contractUnoinScheduleCmb');
		var occupation = this.lookupReference('contractUnoinScheduleOccupationCmb').getValue();
		var payRate = this.lookupReference('txtPayRate');
		var rateUnits = this.lookupReference('cmbRateUnits');
		var isPayPremiumOT = this.lookupReference('cbIsPayPremiumOT');
		var payPremiumOTBasedOn = this.lookupReference('txtPayPremiumOTBasedOn');
		var guaranteeDays = this.lookupReference('txtGuaranteeDays');
		var guaranteeHours = this.lookupReference('txtGuaranteeHours');
		if (occupation == null) {
			Helper.showMessage('Error','You must select occupation',null,Ext.MessageBox.ERROR);
			return false;
		}
		if (payRate.getRawValue().length < 1 || payRate <= 0) {
			Helper.showMessage('Error','You must enter a pay rate',null,Ext.MessageBox.ERROR);
			return false;
		}
		if (rateUnits.getRawValue().length < 1) {
			Helper.showMessage('Error','You must select the pay units (H/D/W)',null,Ext.MessageBox.ERROR);
			return false;
		}
		if (rateUnits.getValue() == 'H') {
			if ((contractUnoinSchedule.getValue() != null) 
					&& (contractUnoinSchedule.getSelectedRecord().get('isDisallowPayHourlyOnTimeCard'))) {
				Helper.showMessage('Error','You cannot pay employees as Hourly under this schedule',null,Ext.MessageBox.ERROR);
				return false;
			} else {
				if ((guaranteeDays.getValue() > 0) 
						&& (contractUnoinSchedule.getValue() != null) 
						&& (contractUnoinSchedule.getSelectedRecord().get('isDisallowPayHourlyGuaranteesOnTimeCard'))) {
					Helper.showMessage('Error','You cannot specify an hourly guarantee under this schedule',null,Ext.MessageBox.ERROR);
					return false;
				}
			}
		}
		if (rateUnits.getValue() == 'D') {
			if ((contractUnoinSchedule.getValue() != null) 
					&& (contractUnoinSchedule.getSelectedRecord().get('isDisallowPayDailyOnTimeCard'))) {
				Helper.showMessage('Error','You cannot pay employees as Daily under this schedule',null,Ext.MessageBox.ERROR);
				return false;
			}
		}
		if (rateUnits.getValue() == 'W') {
			if ((contractUnoinSchedule.getValue() != null) 
					&& (contractUnoinSchedule.getSelectedRecord().get('isDisallowPayWeeklyOnTimeCard'))) {
				Helper.showMessage('Error','You cannot pay employees as Weekly under this schedule',null,Ext.MessageBox.ERROR);
				return false;
			}
		}
		if (isPayPremiumOT.getValue()) {
			if (payPremiumOTBasedOn.getRawValue().length < 1) {
				Helper.showMessage('Error','You must enter Pay Premium OT Based On when Pay Premium OT is checked',null,Ext.MessageBox.ERROR);
				return false;
			}
		} else {
			if ((payPremiumOTBasedOn.getRawValue().length > 0)
					&& (payPremiumOTBasedOn.getRawValue() > 0)) {
				Helper.showMessage('Error','You must not enter Pay Premium OT Based On when Pay Premium OT is not checked',null,Ext.MessageBox.ERROR);
				return false;
			}
		}
		if (rateUnits.getValue() == 'W') {
			if (guaranteeDays.getValue() < 1) {
				Helper.showMessage('Error','For a weekly rate, you must enter the guaranteed days',null,Ext.MessageBox.ERROR);
				return false;
			}
		} else {
			guaranteeDays.setValue(0);
		}
		if (guaranteeHours.getRawValue().length < 1) {
			Helper.showMessage('Error','You must enter a valid number for guaranteed hours',null,Ext.MessageBox.ERROR);
			return false;
		}
		if ((guaranteeHours.getValue() > 24)
				&& ((rateUnits.getValue() == 'H') || (rateUnits.getValue() == 'D') )) {
			Helper.showMessage('Error','Must be Weekly when Guaranteed hours greater than 24',null,Ext.MessageBox.ERROR);
			return false;
		} else if (((guaranteeHours.getValue() < 1)
				&& (rateUnits.getValue() != 'H'))) {
			Helper.showMessage('Error','Must be Hourly when guaranteed hours less than 1',null,Ext.MessageBox.ERROR);
			return false;
		}
		if ((guaranteeHours.getValue() < 24)
				&& ((rateUnits.getValue() == 'W'))) {
			Helper.showMessage('Error','Cannot be Weekly when guaranteed hours less than 24',null,Ext.MessageBox.ERROR);
			return false;
		}*/
		this.addOccupationBtnClick();
		return true;
		
	},
	
	onRateUnitSelect : function() {
//		this.setOTFields();
	},
	
	setFieldValue : function() {
		if (Helper.isVenueClient()) {
			this.lookupReference('txtCardNumber').show();
			this.lookupReference('txtCardNumber').setValue();
		} else {
			this.lookupReference('txtCardNumber').hide();
			this.lookupReference('txtCardNumber').setValue("");
		}
	},
	
	setOTFields : function() {
		var visPremPay = false;
		var visScaleOtPay = false;
//		var visHourlyPay = false;
		var tempHideGtyInd = false;
		
		var contractUnoinSchedule = this.lookupReference('contractUnoinScheduleCmb');
		var rateUnits = this.lookupReference('cmbRateUnits');
		
		if ((contractUnoinSchedule.getValue() != null) && (contractUnoinSchedule.getSelectedRecord().get('isHideGuaranteeHours') != null)) {
			if (contractUnoinSchedule.getSelectedRecord().get('isHideGuaranteeHours') == 1) {
				tempHideGtyInd = true;
			}
		}
		if (tempHideGtyInd) {
			var tempGty = contractUnoinSchedule.getSelectedRecord().get('guaranteeHours');
			if (tempGty > 24) {
				rateUnits.setValue('W');
			} else {
				if (rateUnits.getValue() == 'W') {
					rateUnits.setValue('D');
				}
			}
		}
		
		if (Helper.isCommercialClient() && Helper.isCommercialProject()) {
			
			if (contractUnoinSchedule.getValue() != null) {
				if (contractUnoinSchedule.getSelectedRecord().get('isUseScaleOTRate') == 1) {
					visScaleOtPay = true;
				}
			} else {
				if ((Helper.getCurrentProjectData() != null) 
						&& (Helper.getCurrentProjectData().isIgnorePremiumOT != 1)) {
					visPremPay = true;
				}
			}
		} else {
			if ((contractUnoinSchedule.getValue() != null) 
					&& (contractUnoinSchedule.getSelectedRecord().get('isUseScaleOTRate') != null) 
					&& (contractUnoinSchedule.getSelectedRecord().get('isUseScaleOTRate') == 1))  {
				visScaleOtPay = true;
			}
			if ((rateUnits.getValue() != null) 
					&& (rateUnits.getValue() == 'W')) {
				visHourlyPay = true;
			}
		}
		
		if (visPremPay) {
			this.lookupReference('isPayPremiumOTColumn').show();
			this.lookupReference('payPremiumOTBasedOnColumn').show();
			this.lookupReference('distantPayPremiumOTBasedOnColumn').show();
		} else {
			this.lookupReference('isPayPremiumOTColumn').hide();
			this.lookupReference('payPremiumOTBasedOnColumn').hide();
			this.lookupReference('distantPayPremiumOTBasedOnColumn').hide();
		}
		
		if (visScaleOtPay) {
			this.lookupReference('hourlyOTRateColumn').show();
			this.lookupReference('distantHourlyOTRateColumn').show();
		} else {
			this.lookupReference('hourlyOTRateColumn').hide();
			this.lookupReference('distantHourlyOTRateColumn').hide();
		}
		
		/*if (visHourlyPay) {
			this.lookupReference('hourlyPayRateColumn').show();
			this.lookupReference('distantHourlyPayRateColumn').show();
			this.lookupReference('txtHourlyPayRate').setDisabled(false);
			this.lookupReference('txtDistantHourlyPayRate').setDisabled(false);
		} else {
			this.lookupReference('hourlyPayRateColumn').hide();
			this.lookupReference('distantHourlyPayRateColumn').hide();
			this.lookupReference('txtHourlyPayRate').setDisabled(true);
			this.lookupReference('txtDistantHourlyPayRate').setDisabled(true);
		}*/
		var columns = this.lookupReference('occupationListGrid').getColumns();
		for(var i = 0 ; i < columns.length ; i++) {
			if(rateUnits.getValue() == 'W') {
				if(columns[this.currentRowIndex,i].dataIndex == 'hourlyPayRate') {
					columns[this.currentRowIndex,i].getEditor().setDisabled(false);
				}
				if(columns[this.currentRowIndex,i].dataIndex == 'distantHourlyPayRate') {
					columns[this.currentRowIndex,i].getEditor().setDisabled(false);
				}
			} else if(rateUnits.getValue() == 'D') {
				if(columns[this.currentRowIndex,i].dataIndex == 'hourlyPayRate') {
					columns[this.currentRowIndex,i].getEditor().setDisabled(true);
				}
				if(columns[this.currentRowIndex,i].dataIndex == 'distantHourlyPayRate') {
					columns[this.currentRowIndex,i].getEditor().setDisabled(true);
				}
			}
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
		
		var projectEmployeeOccupationGrid = me.lookupReference('occupationListGrid');
		var projectEmployeeOccupationStore = projectEmployeeOccupationGrid.getStore();
		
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
		/*if (projectEmployeeOccupationStore.data.items.length > 0) {
			for (var i = 0; i < projectEmployeeOccupationStore.data.items.length; i++) {
				
				var record = projectEmployeeOccupationStore.data.items[i].getData();
//				record.deleted = 1;
				me.lookupReference('txtDeleted').setValue(1);
			}
		}*/
		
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
	
	// On Grid Data selection populate detail form
    onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store feeTypeId
			me.projectEmployeeId = selectedRecord.get('projectEmployeeId');
			
			me.currentForm = me.lookupReference('projectEmployeeForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.loadDependentComboStore(selectedRecord);
			me.enableButtonsOnRecordSelection(me.currentForm);
			me.lookupReference('btnReimbursement').show();
			
			var clientEmpBtn = Ext.ComponentQuery.query('button[text="Client-Emp"]', me.getView())[0];
			
			if (clientEmpBtn != undefined) {
				clientEmpBtn.setDisabled(false);
			}
			me.modifiedRecords = [];
			var projectEmployeeOccupationStore = me.getStore('occupationListStore');
			projectEmployeeOccupationStore.getProxy().setExtraParams({
				projectEmployeeId : selectedRecord.get('projectEmployeeId')
			});
//			projectEmployeeOccupationStore.load();
			
			projectEmployeeOccupationStore.load(function(records,operation,success) {
				if (success) {
					Ext.MessageBox.hide();
					if (records.length > 0) {
						var rowEditing = me.lookupReference('occupationListGrid').getPlugin('rowediting');
						rowEditing.cancelEdit();

				        rowEditing.startEdit(0, 0);
					}
				}
			});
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
	},

	onClearBtnClick : function(btn) {
		var me = this ;
		me.resetFormFields(this.lookupReference('projectEmployeeForm'));
		me.initViewModel();
		me.lookupReference('btnReimbursement').hide();
		me.modifiedRecords = [];
		me.lookupReference('occupationListGrid').getStore().removeAll();
	},
	
	onRefreshBtnClick : function(btn) {
		var me = this ;
		me.reloadGrid(this.lookupReference('projectEmployeeGrid'), this.lookupReference('projectEmployeeForm'));
		me.initViewModel();
		me.lookupReference('btnReimbursement').hide();
		me.modifiedRecords = [];
		me.lookupReference('occupationListGrid').getStore().removeAll();
	},
	
	onSaveBtnClick : function() {
		var me = this;
		me.currentForm = me.lookupReference('projectEmployeeForm');
		me.currentGrid = me.lookupReference('projectEmployeeGrid');
		var formFieldValues = me.prepareRequestObject();
		//Mixin - function to save the form
		if (me.currentForm.isValid()) {
			if (formFieldValues.projectEmployeeId != null && formFieldValues.projectEmployeeId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.modifiedRecords = [];
			me.lookupReference('occupationListGrid').getStore().removeAll();
		}
	},
	
	prepareRequestObject : function() {
		var me = this;	
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		this.currentForm = me.lookupReference('projectEmployeeForm');
		this.currentGrid = me.lookupReference('projectEmployeeGrid');
		
		var projectEmployeeForm = me.lookupReference('projectemployeesform').getValues();
		var formValues = projectEmployeeForm;
		formValues.projectId = headerProjectCombo.getValue();
		formValues.clientId = Helper.getCurrentClientData().clientId;

		var projectEmployeeOccupationGrid = me.lookupReference('occupationListGrid');
		var projectEmployeeOccupationStore = projectEmployeeOccupationGrid.getStore();
		
		var projectEmployeeOccupationDtoList = [];
		for (var i = 0; i < projectEmployeeOccupationStore.data.items.length; i++) {
			
			var peRecord = projectEmployeeOccupationStore.data.items[i].getData();//projectEmployeeOccupationStore.data.items[i];
			peRecord.isPayPremiumOT = this.lookupReference('cbIsPayPremiumOT').getValue() ? 1 : 0;
			peRecord.updateDatetime = null;
			projectEmployeeOccupationDtoList.push(peRecord);
		}
		me.modifiedRecords.forEach(function(record){
			record[0].data.deleted = 1;
			record[0].data.isPayPremiumOT = record[0].data.isPayPremiumOT ? 1 : 0;
			record[0].data.updateDatetime = null;
			projectEmployeeOccupationDtoList.push(record[0].data);
		});
		formValues.projectEmployeeOccupationDtoList = projectEmployeeOccupationDtoList;
		return formValues;
	},
	
	setTrackingKeys : function() {
		var me = this;
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if(trackingKeyRecord != undefined) {
			
			if(trackingKeyRecord.tk1Allow == 1) {
				me.lookupReference('tk1Label').setText(trackingKeyRecord.tk1Name);
				me.lookupReference('tk1DefaultColumn').setText("FROM: "+trackingKeyRecord.tk1Name);
				me.lookupReference('tk1Label').show();
				me.lookupReference('tk1Default').show();
				me.lookupReference('distantTk1Default').show();
				me.lookupReference('tk1DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk1DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk1DefaultColumn').setText("TO: "+trackingKeyRecord.tk1Name);
					me.lookupReference('distantTk1DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk1Label').hide();
				me.lookupReference('tk1Default').hide();
				me.lookupReference('distantTk1Default').hide();
				me.lookupReference('tk1DefaultColumn').hide();
				me.lookupReference('distantTk1DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk2Allow == 1) {
				me.lookupReference('tk2Label').setText(trackingKeyRecord.tk2Name);
				me.lookupReference('tk2DefaultColumn').setText("FROM: "+trackingKeyRecord.tk2Name);
				me.lookupReference('tk2Label').show();
				me.lookupReference('tk2Default').show();
				me.lookupReference('distantTk2Default').show();
				me.lookupReference('tk2DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk2DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk2DefaultColumn').setText("TO: "+trackingKeyRecord.tk2Name);
					me.lookupReference('distantTk2DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk2Label').hide();
				me.lookupReference('tk2Default').hide();
				me.lookupReference('distantTk2Default').hide();
				me.lookupReference('tk2DefaultColumn').hide();
				me.lookupReference('distantTk2DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk3Allow == 1) {
				me.lookupReference('tk3Label').setText(trackingKeyRecord.tk3Name);
				me.lookupReference('tk3DefaultColumn').setText("FROM: "+trackingKeyRecord.tk3Name);
				me.lookupReference('tk3Label').show();
				me.lookupReference('tk3Default').show();
				me.lookupReference('distantTk3Default').show();
				me.lookupReference('tk3DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk3DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk3DefaultColumn').setText("TO: "+trackingKeyRecord.tk3Name);
					me.lookupReference('distantTk3DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk3Label').hide();
				me.lookupReference('tk3Default').hide();
				me.lookupReference('distantTk3Default').hide();
				me.lookupReference('tk3DefaultColumn').hide();
				me.lookupReference('distantTk3DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk4Allow == 1) {
				me.lookupReference('tk4Label').setText(trackingKeyRecord.tk4Name);
				me.lookupReference('tk4DefaultColumn').setText("FROM: "+trackingKeyRecord.tk4Name);
				me.lookupReference('tk4Label').show();
				me.lookupReference('tk4Default').show();
				me.lookupReference('distantTk4Default').show();
				me.lookupReference('tk4DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk4DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk4DefaultColumn').setText("TO: "+trackingKeyRecord.tk4Name);
					me.lookupReference('distantTk4DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk4Label').hide();
				me.lookupReference('tk4Default').hide();
				me.lookupReference('distantTk4Default').hide();
				me.lookupReference('tk4DefaultColumn').hide();
				me.lookupReference('distantTk4DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk5Allow == 1) {
				me.lookupReference('tk5Label').setText(trackingKeyRecord.tk5Name);
				me.lookupReference('tk5DefaultColumn').setText("FROM: "+trackingKeyRecord.tk5Name);
				me.lookupReference('tk5Label').show();
				me.lookupReference('tk5Default').show();
				me.lookupReference('distantTk5Default').show();
				me.lookupReference('tk5DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk5DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk5DefaultColumn').setText("TO: "+trackingKeyRecord.tk5Name);
					me.lookupReference('distantTk5DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk5Label').hide();
				me.lookupReference('tk5Default').hide();
				me.lookupReference('distantTk5Default').hide();
				me.lookupReference('tk5DefaultColumn').hide();
				me.lookupReference('distantTk5DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk6Allow == 1) {
				me.lookupReference('tk6Label').setText(trackingKeyRecord.tk6Name);
				me.lookupReference('tk6DefaultColumn').setText("FROM: "+trackingKeyRecord.tk6Name);
				me.lookupReference('tk6Label').show();
				me.lookupReference('tk6Default').show();
				me.lookupReference('distantTk6Default').show();
				me.lookupReference('tk6DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk6DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk6DefaultColumn').setText("TO: "+trackingKeyRecord.tk6Name);
					me.lookupReference('distantTk6DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk6Label').hide();
				me.lookupReference('tk6Default').hide();
				me.lookupReference('distantTk6Default').hide();
				me.lookupReference('tk6DefaultColumn').hide();
				me.lookupReference('distantTk6DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk7Allow == 1) {
				me.lookupReference('tk7Label').setText(trackingKeyRecord.tk7Name);
				me.lookupReference('tk7DefaultColumn').setText("FROM: "+trackingKeyRecord.tk7Name);
				me.lookupReference('tk7Label').show();
				me.lookupReference('tk7Default').show();
				me.lookupReference('distantTk7Default').show();
				me.lookupReference('tk7DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk7DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk7DefaultColumn').setText("TO: "+trackingKeyRecord.tk7Name);
					me.lookupReference('distantTk7DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk7Label').hide();
				me.lookupReference('tk7Default').hide();
				me.lookupReference('distantTk7Default').hide();
				me.lookupReference('tk7DefaultColumn').hide();
				me.lookupReference('distantTk7DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk8Allow == 1) {
				me.lookupReference('tk8Label').setText(trackingKeyRecord.tk8Name);
				me.lookupReference('tk8DefaultColumn').setText("FROM: "+trackingKeyRecord.tk8Name);
				me.lookupReference('tk8Label').show();
				me.lookupReference('tk8Default').show();
				me.lookupReference('distantTk8Default').show();
				me.lookupReference('tk8DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk8DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk8DefaultColumn').setText("TO: "+trackingKeyRecord.tk8Name);
					me.lookupReference('distantTk8DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk8Label').hide();
				me.lookupReference('tk8Default').hide();
				me.lookupReference('distantTk8Default').hide();
				me.lookupReference('tk8DefaultColumn').hide();
				me.lookupReference('distantTk8DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk9Allow == 1) {
				me.lookupReference('tk9Label').setText(trackingKeyRecord.tk9Name);
				me.lookupReference('tk9DefaultColumn').setText("FROM: "+trackingKeyRecord.tk9Name);
				me.lookupReference('tk9Label').show();
				me.lookupReference('tk9Default').show();
				me.lookupReference('distantTk9Default').show();
				me.lookupReference('tk9DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk9DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk9DefaultColumn').setText("TO: "+trackingKeyRecord.tk9Name);
					me.lookupReference('distantTk9DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk9Label').hide();
				me.lookupReference('tk9Default').hide();
				me.lookupReference('distantTk9Default').hide();
				me.lookupReference('tk9DefaultColumn').hide();
				me.lookupReference('distantTk9DefaultColumn').hide();
			}
			
			if(trackingKeyRecord.tk10Allow == 1) {
				me.lookupReference('tk10Label').setText(trackingKeyRecord.tk10Name);
				me.lookupReference('tk10DefaultColumn').setText("FROM: "+trackingKeyRecord.tk10Name);
				me.lookupReference('tk10Label').show();
				me.lookupReference('tk10Default').show();
				me.lookupReference('distantTk10Default').show();
				me.lookupReference('tk10DefaultColumn').show();
				if ("VENUE"== Helper.getCurrentClientData().clientType.toUpperCase()) {
					me.lookupReference('distantTk10DefaultColumn').hide();
				} else {
					me.lookupReference('distantTk10DefaultColumn').setText("TO: "+trackingKeyRecord.tk10Name);
					me.lookupReference('distantTk10DefaultColumn').show();
				}
				
			} else {
				me.lookupReference('tk10Label').hide();
				me.lookupReference('tk10Default').hide();
				me.lookupReference('distantTk10Default').hide();
				me.lookupReference('tk10DefaultColumn').hide();
				me.lookupReference('distantTk10DefaultColumn').hide();
			}
		}
	}
});
