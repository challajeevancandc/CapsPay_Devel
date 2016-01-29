/**
 * Project - Report Group Detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.reportgroupdetail.ReportGroupDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.project-reportgroupdetail-viewctrl',
	onReportGroupDetailRender : function() {
		var me = this;
		//load report list
		var reportGroupStore = me.getStore('reportGroupDetailList');
	 /*   var reportGroupName = Helper.getCurrentProjectData().reportGroupName;*/
		var reportGroupName = Helper.getCurrentProjectData().reportGroupName;
		this.lookupReference('reportGroupDspField').setValue(reportGroupName);
		reportGroupStore.getProxy().setExtraParams({'reportGroupId' : Helper.getCurrentProjectData().reportGroupId});
		reportGroupStore.load();
		// Searching the save button
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(false);
		}
		if (refreshBtn) {
			// enabling refresh button
			refreshBtn.setDisabled(false);
		}
	},
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		var form = me.lookupReference('reportGroupDetailForm');
		var grid = me.lookupReference('reportGroupDetailGrid');
		var formFieldValues = form.getValues();
		formFieldValues.reportGroupId = Helper.getCurrentProjectData().reportGroupId;
		var selectedRecord = me.lookupReference('reportGroupDetailGrid').getSelection()[0];
		if(selectedRecord != undefined) {
			formFieldValues.reportId = selectedRecord.get('reportId');
			formFieldValues.reportName = selectedRecord.get('reportName');
			formFieldValues.reportCode = selectedRecord.get('reportCode');
		}
		//Mixin - function to save the form
		// update the record
		if(form.isValid()) {
			if (formFieldValues.reportGroupDetailId != null && formFieldValues.reportGroupDetailId != '') { 
				me.saveFormDetails(grid, form, formFieldValues, true);
			} else { // new record saving
				me.saveFormDetails(grid, form, formFieldValues, false);
			}
		}
	},
	onResetDefaultBtnClick : function(btn) {
		// write code for Copy TimeCards
		var me = this;
		Helper.showConfirmation('Are you sure you want to reset this row?', 'Confirm', me.payout);
	},
	/*
	 * used this viewmodel initialization function to disable the save
	 * button when viewmodel is initializing
	 */
	initViewModel : function(viewModel) {
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', this.getView())[0];
		if (saveBtn != undefined) {
			saveBtn.setDisabled(true);
		}
		if (refreshBtn != undefined) {
			refreshBtn.setDisabled(true);
		}
	}
	
});
