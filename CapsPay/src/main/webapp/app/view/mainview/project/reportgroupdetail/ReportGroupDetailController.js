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
		var reportGroupStore = me.getStore('reportGroupDetailProjectList');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		reportGroupStore.getProxy().setExtraParams({'projectId' : projectCmb.getValue()});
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
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var selectedRecord = me.lookupReference('reportGroupDetailGrid').getSelection()[0];
		if(selectedRecord != undefined) {
			formFieldValues.reportId = selectedRecord.get('reportId');
			formFieldValues.reportName = selectedRecord.get('reportName');
			formFieldValues.reportCode = selectedRecord.get('reportCode');
			formFieldValues.projectId = projectCmb.getValue();
		}
		//Mixin - function to save the form
		// update the record
		if(form.isValid()) {
			if (formFieldValues.reportGroupDetailProjectId != 0 && formFieldValues.reportGroupDetailProjectId != '') { 
				me.saveFormDetails(grid, form, formFieldValues, true, true);
			} else { // new record saving
				me.saveFormDetails(grid, form, formFieldValues, false, true);
			}
		}
	},
	
	onResetDefaultBtnClick : function(btn) {
		
		// write code for Copy TimeCards
		var me = this;
		//Helper.showConfirmation('Are you sure you want to reset this row?', 'Confirm', me.deletefunction());
		me.deletefunction();

	},
	
	deletefunction :function(){
		var me = this;
		me.currentForm =  me.lookupReference('reportGroupDetailForm');
		me.currentGrid = me.lookupReference('reportGroupDetailGrid');
		var selectedRecord  = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
		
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
