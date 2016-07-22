/**
 * Project - Report Group Detail ViewController.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.reportgroupdetail.ProjectReportGroupDetailController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.project-reportgroupdetail-viewctrl',

	onReportGroupDetailRender : function() {
		var me = this;
		var reportGroupName = Helper.getCurrentProjectData().reportGroupName;
		me.lookupReference('reportGroupDspField').setValue(reportGroupName);
		//load report list
		var reportGroupStore = me.getStore('reportGroupDetailProjectList');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		reportGroupStore.getProxy().setExtraParams({'projectId' : projectCmb.getValue()});
		reportGroupStore.load();
	},
	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			//Getting the current form object
			me.currentForm = me.lookupReference('projectReportGroupDetailForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			me.enbaleDisableButtons(false);
		}
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		var reportGroupName = Helper.getCurrentProjectData().reportGroupName;
		me.lookupReference('reportGroupDspField').setValue(reportGroupName);
		me.reloadGrid(me.lookupReference('projectReportGroupDetailGrid'),me.lookupReference('projectReportGroupDetailForm'));
		me.enbaleDisableButtons(true);
	},
	
	enbaleDisableButtons : function(isEnabled){
		var me = this;
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		//var refreshBtn = Ext.ComponentQuery.query('button[text="Refresh"]', me.getView())[0];
		var resetToDefaultBtn = Ext.ComponentQuery.query('button[text="Reset to Default"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(isEnabled);
		}
		/*if (refreshBtn) {
			// enabling save button
			refreshBtn.setDisabled(isEnabled);
		}*/
		if (resetToDefaultBtn) {
			// enabling save button
			resetToDefaultBtn.setDisabled(isEnabled);
		}
	},
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		
		var me = this;
		var form = me.lookupReference('projectReportGroupDetailForm');
		var grid = me.lookupReference('projectReportGroupDetailGrid');
		var formFieldValues = form.getValues();
		formFieldValues.reportGroupId = Helper.getCurrentProjectData().reportGroupId;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var selectedRecord = me.lookupReference('projectReportGroupDetailGrid').getSelection()[0];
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
			me.enbaleDisableButtons(true);
		}
	},
	
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('projectReportGroupDetailForm'));
		me.enbaleDisableButtons(true);
	},
	
	onResetDefaultBtnClick : function(btn) {
		var me = this;
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to reset this row?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					//Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					me.resetToDefaults();
					} else {
					return;
				}
			}

		});

	},
	
	resetToDefaults :function(){
		var me = this;
		me.currentForm =  me.lookupReference('projectReportGroupDetailForm');
		me.currentGrid = me.lookupReference('projectReportGroupDetailGrid');
		var selectedRecord  = me.currentGrid.getSelectionModel().getSelection()[0].data;
		delete selectedRecord["id"];
		selectedRecord.deleted = 1;
		selectedRecord.updateDatetime = null;
		me.saveFormDetails(me.currentGrid, me.currentForm, selectedRecord, true, true);
		me.enbaleDisableButtons(true);
		
	},
	
	/*
	 * used this viewmodel initialization function to disable the save
	 * button when viewmodel is initializing
	 */
	initViewModel : function(viewModel) {
		var me = this;
		me.enbaleDisableButtons(true);
	}
	
});
