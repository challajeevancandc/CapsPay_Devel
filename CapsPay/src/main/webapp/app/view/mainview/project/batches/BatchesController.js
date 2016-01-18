/**
* view controller of Batches view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.project.batches.BatchesController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.project-batches-viewctrl',
    requires : ['CapsPay.view.mainview.project.batches.SignatorySearchWin',
                'CapsPay.view.mainview.project.batches.NoteWin',
                'CapsPay.view.mainview.project.batches.CopyTimeCardsWin'],
    
    onFindSignatoryBtnClick : function(btn){
    	//open tax type search window
    	Ext.create('CapsPay.view.mainview.project.batches.SignatorySearchWin');
    },
    onNotesBtnClick : function(btn) {
		// write code for notes
		Ext.create('CapsPay.view.mainview.project.batches.NoteWin');
	},
	onWorkBatchBtnClick : function(btn){
		//Write code here for Work Batch 
		Helper.showScreen("Timecards","Timecards", "timecards-icon",'batch-timecard',this);
	},
	onCopyTimeCardsBtnClick : function(btn) {
		// write code for Copy TimeCards
		var me = this;
		Helper.showConfirmation(
				'Are you sure you want to copy timecards from batch to batch?',
				'Confirm', me.copyTimeCards);
	},
	onCopyToDiffProjectsBtnClick : function(btn) {
		// write code for move cards
		Ext.create('CapsPay.view.mainview.project.batches.CopyTimeCardsWin');
	},
	
	setFieldValues : function() {
		var me = this;
		if (Helper.isCommercialClient()) {
			me.lookupReference('shootDaysCmb').show();
			me.lookupReference('payPremiumOvertimeCb').show();
			me.lookupReference('dspNote').show();
			me.lookupReference('shootDaysGrid').show();
		} else {
			me.lookupReference('shootDaysCmb').hide();
			me.lookupReference('payPremiumOvertimeCb').hide();
			me.lookupReference('dspNote').hide();
			if (Helper.isVenueClient()) {
				me.lookupReference('shootDaysGrid').show();
			} else {
				me.lookupReference('shootDaysGrid').hide();
			}
			
		}
	},

	onShootDaysSelect : function() {
		var me = this;
//		me.isValidWorkStartDate();
		var workStartDate = me.lookupReference('txtWorkStartDate');
		if (workStartDate.getRawValue().length < 10) {
			Helper.showMessage('Error','You must enter a start date for the batch before adding shoot days',null,Ext.MessageBox.ERROR);
			workStartDate.focus();
			return false;
		} else {
			var shootDays = me.lookupReference('shootDaysCmb').getValue();
			me.setDefaultGrid(shootDays);
		}
		
	},
	
	setDefaultGrid : function(shootDays) {
        if (Helper.isVenueClient()) { 
        	this.lookupReference('batchDefaultListGrid').getStore().removeAll();
		}
        
        var store = this.lookupReference('batchDefaultListGrid').getStore();
        var gridRows = store.getCount();
        var newRows = shootDays - gridRows;
        
        var newRec = null;
        
        if (gridRows != 0) {
        	newRec = store.getAt(gridRows-1); //get last record in grid
        }
        
        if(newRows > 0) {
        	for (var i = 0; i < newRows; i++) {
        		var rowEditing = this.lookupReference('batchDefaultListGrid').getPlugin('rowediting');
        		rowEditing.cancelEdit();
        		 // Create a model instance
                var newBatchDefault = Ext.create('CapsPay.model.project.BatchDefault', {
//                	batchDefaultId : 0
                });
                this.isNewRecord = true;
                this.newRecordId = newBatchDefault.get('batchDefaultId');
                
        		newBatchDefault.data.batchDefaultId = 0;
                store.insert(0, newBatchDefault);

//                rowEditing.startEdit(0, 0);
        	}
		
        } else {
        	for (var i = gridRows - 1; i >= shootDays; i--) {
        		newRec = store.getAt(i);
        		store.remove(newRec);
        	}
        }
	},
	
	onUseFrenchHoursChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('txtFrenchHoursDay1').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay2').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay3').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay4').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay5').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay6').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay7').setDisabled(false);
		} else {
			me.lookupReference('txtFrenchHoursDay1').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay2').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay3').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay4').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay5').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay6').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay7').setDisabled(true);
		}
	},
	
	setDefaultOfficeValue : function(store, records, success) {
		var me = this;
		if (store.getCount() > 0) {
			me.lookupReference('processingOfficeCmb').setValue(store.first().data.officeId);
			me.lookupReference('officeInvoiceCmb').setValue(me.lookupReference('processingOfficeCmb').getValue());
		}
	},
	
	onBatchStatusSelect : function() {
		var me = this;
		me.loadBatchList();
	},
	
	showAllProjectBatchClick : function() {
		var me = this;
		me.loadBatchList();
	},
	
	loadBatchList : function() {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var searchBatchStatus = me.lookupReference('searchBatchStatusCmb').getValue();
		var clientUser = Helper.isClientUser() ? 1 : 0;
		
		var batchStore = me.getStore('batchesList');
		
		// to load Batches
		if(me.lookupReference('showBatchesCb').getValue() == true) {
			batchStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : null,
				'batchStatus' : searchBatchStatus,
				'clientUser' : clientUser
			});
			batchStore.load();
		} else {
			batchStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue(),
				'batchStatus' : searchBatchStatus,
				'clientUser' : clientUser
			});
			batchStore.load();
		}
	},
	
	onBatchViewRender : function() {
		var me = this;
		me.setFieldValues();
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientType = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('clientType');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var searchBatchStatus = me.lookupReference('searchBatchStatusCmb').getValue();
		var clientUser = Helper.isClientUser() ? 1 : 0;
		
		var batchStore = me.getStore('batchesList');
		var projectLocationStore = me.getStore('projectLocationComboList');
		var workZoneStore = me.getStore('workZoneComboList');
		
		// to load Batches
		if(projectCmb.getValue()) {
			batchStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue(),
				'batchStatus' : searchBatchStatus,
				'clientUser' : clientUser
			});
			batchStore.load();
		}
		
		//to load project location combo
		if(projectCmb.getValue()) {
			projectLocationStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue()
			});
			projectLocationStore.load();
			projectLocationStore.load(function(records,operation,success){
				if(success){
					if(projectLocationStore.getCount() == 1){
						me.lookupReference('locationCmb').setValue(projectLocationStore.first().data.projectLocationId);
					}
				}
			});
		}
		
		workZoneStore.getProxy().setExtraParams({
			'contractType' : clientType,
			'unionLocalId' : 0
		});
		workZoneStore.load();
		
	},
	
	onGridEditorBeforeEdit : function(editor, ctx, eOpts) {
		this.currentRowIndex = ctx.rowIdx;
		this.currentColIndex = ctx.colIdx;
		ctx.record.set('shootDate', ctx.record.getData().shootDate.substring(0,10));
	},
	
	onGridEditorEdit: function (editor, ctx, eOpts) {
	    ctx.record.set('deleted', 0);
//	    var sdate = this.changeShootDateFormat(ctx.record.getData().shootDate);
	    ctx.record.set('shootDate', sdate);
	    this.isNewRecord = false;
		this.newRecordId = null;
	},

	changeShootDateFormat : function (value) {
		return value ? Ext.util.Format.date(value,'Y-m-d') : '';
	},
	
	onGridEditorCancelEdit: function (editor, ctx, eOpts) {
	    if (this.newRecordId && ctx.record.get('batchDefaultId') === this.newRecordId && this.isNewRecord) {
	        ctx.grid.getStore().remove(ctx.record);
	        this.isNewRecord = false;
	        this.newRecordId = null;
	    }
	},
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			//Getting the current form object
			Helper.showProgressWin('Loading...','Please wait...');
			var me =  this;
			// store feeTypeId
			me.batchId = selectedRecord.get('batchId');
			
			me.currentForm = me.lookupReference('batchesForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			Ext.MessageBox.hide();
			var batchDefaultStore = me.getStore('batchDefaultListStore');
			batchDefaultStore.getProxy().setExtraParams({
				batchId : selectedRecord.get('batchId')
			});
//			batchDefaultStore.load();
			
			batchDefaultStore.load(function(records,operation,success) {
				if (success) {
					
					if (records.length > 0) {
						var shootDays = batchDefaultStore.getCount();
						me.lookupReference('shootDaysCmb').setValue(shootDays);
//						var rowEditing = me.lookupReference('batchDefaultListGrid').getPlugin('rowediting');
//						rowEditing.cancelEdit();
//
//				        rowEditing.startEdit(0, 0);
					}
				}
			});
		}
	},
	
	onSaveBtnClick : function() {
		var me = this;
		me.currentForm = me.lookupReference('batchesForm');
		me.currentGrid = me.lookupReference('batchesGrid');
		var formFieldValues = me.prepareRequestObject();
		//Mixin - function to save the form
		if (me.currentForm.isValid()) {
			if (formFieldValues.batchId != null && formFieldValues.batchId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
			me.lookupReference('batchDefaultListGrid').getStore().removeAll();
		}
	},
	
	prepareRequestObject : function() {
		var me = this;	
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var headerBatchCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		this.currentForm = me.lookupReference('batchesForm');
		this.currentGrid = me.lookupReference('batchesGrid');
		
		var batchesForm1 = me.lookupReference('batchesForm1').getValues();
		var batchesForm2 = me.lookupReference('batchesForm2').getValues();
		var formValues = batchesForm2;
		formValues.batchId = batchesForm1.batchId;
		formValues.batchStatus = me.lookupReference('batchStatus').getValue();
		formValues.batchDescription = batchesForm1.batchDescription;
		formValues.workStartDate = batchesForm1.workStartDate;
		formValues.dueDate = batchesForm1.dueDate;
		formValues.payDate = me.lookupReference('payDate').getValue();;
		formValues.isAllowPremiumOT = batchesForm1.isAllowPremiumOT;
		
		formValues.projectId = headerProjectCombo.getValue();
		formValues.batchIdTo = headerBatchCombo.getValue();
		
//		formValues.clientId = Helper.getCurrentClientData().clientId;

		var batchDefaultGrid = me.lookupReference('batchDefaultListGrid');
		var batchDefaultStore = batchDefaultGrid.getStore();
		
		var batchDefaultDtoList = [];
		for (var i = 0; i < batchDefaultStore.data.items.length; i++) {
			
			var record = batchDefaultStore.data.items[i].getData();//batchDefaultStore.data.items[i];
			var sdate = this.changeShootDateFormat(record.shootDate.substring(0,10));
			record.shootDate = sdate;
			record.updateDatetime = null;
			batchDefaultDtoList.push(record);
		}
		formValues.batchDefaultDtoList = batchDefaultDtoList;
		return formValues;
	}
	
});
