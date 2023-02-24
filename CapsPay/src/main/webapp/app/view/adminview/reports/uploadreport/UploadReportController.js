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
		this.currentForm = this.lookupReference('uploadReportForm');
		this.currentGrid = this.lookupReference('uploadReportGrid');
		var formFieldValues = this.currentForm.getValues();
		formFieldValues.reportName = this.lookupReference('reportCmb').getRawValue();
		formFieldValues.isUploadToFMS = this.lookupReference('isUploadToFMS').getValue().isUploadToFMS;
		var gridReportcount = this.currentGrid.store.data.length;
		var i;
		for (i = 0; i < gridReportcount; i++) {
			if (this.currentGrid.store.data.items[i].data.reportId == formFieldValues.reportId && (formFieldValues.uploadReportsId == null || formFieldValues.uploadReportsId == '')) {
				Helper.showMessage('Error', 'Report is already added...', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		var gridValue = this.currentGrid.store.data;
		// update the record
		if (this.currentForm.isValid()) {
			if (formFieldValues.uploadReportsId != null && formFieldValues.uploadReportsId != '') {
				//formFieldValues.createdOn = gridValue.createdOn;
				formFieldValues.createdBy = gridValue.items[0].data.createdBy; 
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, true);
			} else { // new record saving
				this.saveFormDetails(this.currentGrid, this.currentForm, formFieldValues, false);
			}
		}
	},

	initViewModel: function(viewModel) {
		var me = this;

	}
});
