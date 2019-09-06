/**
 * view controller of EmployeeCheck view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckSearchController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.inquiry-employeechecksearch-viewctrl',
//	requires : ['CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckSearch'],
	parentViewController : null,
	
	onEmployeeCheckRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.parentViewController.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
			me.parentViewController.lookupReference('checkNum').setValue(selectedRecord.get('checkNumber'));
			me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('payeeSSN'));
			me.parentViewController.lookupReference('dspCurrentEmployee').setValue(selectedRecord.get('payeeName'));
			me.parentViewController.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('payeeCorp'));
			me.parentViewController.getEmployeeCheckList();
			me.getView().destroy();
		}
	}	
});
