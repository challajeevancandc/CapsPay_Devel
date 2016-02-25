/**
* view controller of DuplicatePayments view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.inquiry-duplicatepayments-viewctrl',
    
    initViewModel : function(viewModel) {
		var me = this;
		me.resetCheckBoxes();
		/*var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		if (projectId != undefined && projectId != null && projectId > 0) {
			me.lookupReference('isShowAllProjectsCb').setValue(false);
		} else {
			me.lookupReference('isShowAllProjectsCb').setValue(true);
		}
		if (batchId != undefined && batchId != null && batchId > 0) {
			me.lookupReference('isShowAllBatchesCb').setValue(false);
		} else {
			me.lookupReference('isShowAllBatchesCb').setValue(true);
		}*/
    },
    
    resetCheckBoxes : function () {
    	var me = this;
    	var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		if (projectId != undefined && projectId != null && projectId > 0) {
			me.lookupReference('isShowAllProjectsCb').setValue(false);
		} else {
			me.lookupReference('isShowAllProjectsCb').setValue(true);
		}
		if (batchId != undefined && batchId != null && batchId > 0) {
			me.lookupReference('isShowAllBatchesCb').setValue(false);
		} else {
			me.lookupReference('isShowAllBatchesCb').setValue(true);
		}
    },
    
    onSearchBtnClick : function(btn) {
		var me = this;
		me.fetchDuplicatePaymentList();
	},
	
	fetchDuplicatePaymentList : function() {
		var me = this;
		var currentForm = me.lookupReference('duplicatePaymentsForm').getValues();
		var clientId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();
		var batchId = Ext.ComponentQuery.query('#headerBatchComboItemId')[0].getValue();
		var duplicatePaymentListStore = me.getStore('duplicatePaymentsList');
		duplicatePaymentListStore.currentPage = 1;
		duplicatePaymentListStore.getProxy().setExtraParams({
			'clientId' : clientId,
			'projectId' : projectId,
			'batchId' : batchId,
			'isCheckPaymentType' : currentForm.isCheckPaymentType,
			'isShowAllBatches' : currentForm.isShowAllBatches,
			'isCheckPerformanceType' : currentForm.isCheckPerformanceType,
			'isCheckCostCode' : currentForm.isCheckCostCode,
			'isCheckCpjn' : currentForm.isCheckCpjn,
			'isShowAllProjects' : currentForm.isShowAllProjects,
			'workStartDateFrom' : currentForm.workStartDateFrom,
			'workStartDateTo' : currentForm.workStartDateTo
		});
		duplicatePaymentListStore.load(function(records, operation,success) {
			if (success) {
				if (duplicatePaymentListStore.getCount() < 1) {
					 Helper.showMessage("Search completed", "No duplicate payments found for these parameters.", null, Ext.MessageBox.ERROR);
				} else {
					 Helper.showMessage("Info", "Inquiry data loaded.", null, Ext.MessageBox.INFO);
				}
			}
		});
	},
	onClearBtnClick : function() {
		var me = this;
		me.getStore('duplicatePaymentsList').getProxy().setExtraParams({});
		me.getStore('duplicatePaymentsList').load();
		me.lookupReference('duplicatePaymentsForm').reset();
		me.lookupReference('duplicatePaymentsGrid').clearFilters(true);
		me.resetCheckBoxes();
	}	
});
