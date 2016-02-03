/**
 * view controller of Batch view
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.batch.BatchController', {
	extend : 'Ext.app.ViewController',
	/*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.inquiry-batch-viewctrl',
/*	requires : [
				'CapsPay.view.mainview.batch.timecards.NoteWin',
				'CapsPay.view.mainview.eor.errorwin.ErrorWin',
				'CapsPay.model.eor.GtnMessage' ],*/

		checkPreviledgeBeforeViewRender : function() {
			// Write code here to enable /hide any button based upon
			// priviledge
		},
		onBatchInquiryViewRender : function() {
			// Write code here to populate default values in view
			// after view render
			var me = this;
			var clientStore = me.getStore('clientComboList');
			var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			me.getClientList(eorCmb.getValue(), "", 0 );
			
			
			var batchInquiryOfficeStore = me.getStore('OfficeComboList');
			batchInquiryOfficeStore.load(function(records, operation, success) {
						if (success && records.length > 0) {
							me.getStore('OfficeComboList').insert(0, { 'officeId' : 0, 'processCenterName' : '* - ALL OFFICES' });
							// set Default value for office combo
							me.lookupReference('batchInquiryOfficeCombo').setValue(0);
						}
					});
			// disable the buttons
			/*me.enableDisablebuttons(null);*/
		},
		
		onClientEnter :  function(field, e) {
			var me = this;
            if (e.getKey() == e.ENTER) {
            	
            	Helper.setClientId(0);
            	me.refreshClientList();	
            }
        },
        refreshClientList : function() {
        	var me = this;
        	var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
        	var clientCombo = me.lookupReference('clientCombo');
        	if (Helper.getClientId() > 0) {
        		//if user locked to one client, don't fetch data
        		var clientStore = me.getStore('clientComboList');
				
				// search for client name in existing store data if not find then make remote method call to fetch client list
            	var recordIndex = clientStore.findExact('clientName',clientCombo.getRawValue(), 0, true, false, false);
            	if (recordIndex >= 0) {
            		clientStore.sort('clientName', 'Asc');
            		var record = clientStore.getAt(recordIndex);
            		clientCombo.setValue(record.get('clientId'));
            	}
            	else {
            		me.getClientList(eorCombo.getValue(),'', 0);
            	}
        	} else {
        		if (Helper.getEorId() > 0) {
        			me.getClientList(eorCombo.getValue(), clientCombo.getRawValue(), clientCombo.getValue());
        		}
        	}
        },

    	getClientList : function(eorId,clientName, clientId) {
        	var me = this;
        	var clientStore = me.getStore('clientComboList');
        	clientStore.getProxy().setExtraParams({
        		'eorId' : eorId,
        		'clientName' : clientName,
        		'clientId' : (clientId == null ? 0 : clientId)
        	});
        	clientStore.load(function(records,operation, success) {
        		if (success) {
        			if (records.length == 1) {
        				var selectedRecord = clientStore.getAt(0);
						var clientCombo = me.lookupReference('clientCombo');
						clientCombo.select(selectedRecord);
						clientCombo.fireEvent('select',clientCombo,selectedRecord);
        			}
        		}
        		
        	});
        },
        
    onClientSelect : function(cmb, record, eOpts) {
		var me = this;
    	var projectComboStore =  me.getStore('projectComboList');
    	projectComboStore.getProxy().setExtraParams({'clientId' : me.lookupReference('clientCombo').getValue(),'projectId' : 0});
    	projectComboStore.load(function(records,operation,success) {
    		if (success) {
    			/*if (records.length > 0)
    			 me.lookupReference('headerProjectCombo').setValue(projectComboStore.first().data.projectId);*/
    		}
    	});
	},
    	
	onInvoiceChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromInvoiceDate', 'toInvoiceDate');
	},
	onBatchCreatedChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromBatchCreatedDate',
				'toBatchCreatedDate');
	},
	onDueChange : function(field, newVal, oldVal, eOpts) {
		this.enableDateField(field, 'fromDueDate', 'toDueDate');
	},
	enableDateField : function(field, fromRef, toRef) {
		if (!field.getValue()) {
			this.lookupReference(fromRef).setValue(new Date());
			this.lookupReference(toRef).setValue(new Date());
		} else {
			this.lookupReference(fromRef).setValue('');
			this.lookupReference(toRef).setValue('');
		}
	},
	onClearBtnClick : function(btn) {
		this.lookupReference('fromInvoiceDate').reset();
		this.lookupReference('toInvoiceDate').reset();
		this.lookupReference('fromBatchCreatedDate').reset();
		this.lookupReference('toBatchCreatedDate').reset();
		this.lookupReference('fromDueDate').reset();
		this.lookupReference('toDueDate').reset();
		this.lookupReference('batchStatusCmb').reset();
		this.lookupReference('clientCombo').reset();
		this.lookupReference('projectCombo').reset();
		this.lookupReference('invoiceNumber').clearValue();
		this.lookupReference('batch').clearValue();
	},
	onSearchBtnClick : function(btn) {
		var me = this;
		me.fetchBatchInquiryList();
	
	},
	fetchBatchInquiryList : function(){

		var me = this;
		var currentForm = me.lookupReference('batchForm').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var batchInquiryListStore = me.getStore('batchInquiryList');
		if (eorId > 0 /*&& ((clienHeaderId != null && clienHeaderId > 0)) && ((projectHeaderId != null && projectHeaderId > 0) || currentForm.isFromAllProjects)*/) {
			
			//preInvoiceGroupListStore.getProxy().jsonData = true;
			batchInquiryListStore.getProxy().setExtraParams({
								'batchId' : currentForm.batchId > 0 ? currentForm.batchId : null,
								'clientId' : currentForm.isFromAllClients ? null : clienHeaderId,
								'projectId' : currentForm.isFromAllProjects ? null : projectHeaderId,
								'batchStatus' : currentForm.status ? currentForm.status : null,
								'invoiceNumber' : currentForm.invoiceNumber,
								'officeId' : currentForm.officeId == 0 ? null : currentForm.officeId,
								'allInvoice' : currentForm.allInvoice == 0 ? null : currentForm.allInvoice,
								'allTrans' : currentForm.allTrans == 0 ? null : currentForm.allTrans,
								'allDue' : currentForm.allDue == 0 ? null : currentForm.allDue,
								'invoiceDateFrom' : currentForm.invoiceDateFrom,
								'invoiceDateTo' : currentForm.invoiceDateTo,								
								'transDateFrom' : currentForm.transDateFrom,
								'transDateTo' : currentForm.transDateTo,
								'dueDateFrom' : currentForm.dueDateFrom,
								'dueDateTo' : currentForm.dueDateTo
							});
			batchInquiryListStore.load(function(records, operation, success) {
				if(success) {
					var result = Ext.decode(operation._response.responseText);
					me.lookupReference('dspTotalPayroll').setValue(result.payrollTotal);
					me.lookupReference('dspTotalInvoice').setValue(result.invoiceTotal);
					me.lookupReference('dspTotalPaid').setValue(result.invoiceTotal);
				}
			});
		} else {
			batchInquiryListStore.removeAll();
		}
	},
	onCSVBtnClick : function(btn) {

	}
});
