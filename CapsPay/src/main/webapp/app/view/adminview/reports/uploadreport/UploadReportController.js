/**
 * Reports - Upload Report ViewController.
 * 
 * @author Khusab
 */

Ext.define('CapsPay.view.adminview.reports.uploadreport.UploadReportController', {
	extend: 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins: ['CapsPay.util.CommonToolbarFunction'],
	alias: 'controller.reports-uploadreport-viewctrl',

	// overriding save functionality
	onSaveBtnClick: function(btn) {
		var me=this;
		me.currentForm = me.lookupReference('uploadReportForm');
		me.currentGrid = me.lookupReference('uploadReportGrid');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.reportName = me.lookupReference('reportCmb').getRawValue();
		//formFieldValues.isUploadToFMS = me.lookupReference('isUploadToFMS').getValue().isUploadToFMS;
		var gridReportcount = me.currentGrid.store.data.length;
		var i;
		for (i = 0; i < gridReportcount; i++) {
			if (me.currentGrid.store.data.items[i].data.reportId == formFieldValues.reportId && (formFieldValues.uploadReportsId == null || formFieldValues.uploadReportsId == '')) {
				Helper.showMessage('Error', 'Report is already added...', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		var gridValue = me.currentGrid.store.data;
		// update the record
		if (me.currentForm.isValid()) {
			if (formFieldValues.uploadReportsId != null && formFieldValues.uploadReportsId != '') {
				//formFieldValues.createdOn = gridValue.items[0].data.createdOn;
				formFieldValues.createdBy = gridValue.items[0].data.createdBy; 
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true,true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false,true);
			}
		}
	},

	initViewModel: function(viewModel) {
		var me = this;

	}
});
