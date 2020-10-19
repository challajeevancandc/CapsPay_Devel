/**
 * Main WorkList - batch cover sheet view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.worklist.batchcoversheet.BatchCoverSheet', {
	extend : 'Ext.container.Container',
	xtype : 'eor-worklist-batchcoversheet',
	title : 'Batch Cover Sheet',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.worklist.batchcoversheet.BatchCoverSheetForm', 'CapsPay.view.mainview.eor.worklist.batchcoversheet.BatchCoverSheetController', 'CapsPay.view.mainview.eor.worklist.batchcoversheet.BatchCoverSheetModel'],
	controller : 'eor-worklist-batchcoversheet-viewctrl',
	viewModel : {
		type : 'eor-worklist-batchcoversheet-viewmodel'
	},
	// added property to get the grid object and form dynamically
	formReference : 'batchCoverSheetForm',
	//End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		tbar : [{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [{
			xtype : 'button',
			text : 'Save',
			margin : '0 0 0 10',
			reference : 'batchCoverSheetSaveBtn',
			handler : 'onSaveBtnClick'
		}, {
			xtype : 'button',
			text : 'Clear',
			margin : '0 0 0 10',
			reference : 'batchCoverSheetClearBtn',
			handler : 'onClearBtnClick'
		}, {
			xtype : 'button',
			text : 'Refresh',
			margin : '0 0 0 10',
			reference : 'batchCoverSheetRefreshBtn',
			handler : 'onRefreshBtnClick'
		}, {
			xtype : 'button',
			text : 'Generate Report',
			margin : '0 0 0 10',
			reference : 'batchCoverSheetGenerateReportBtn',
			handler : 'onGenerateReportBtnClick'
		}]
	}],
	xtype : 'eor-worklist-batchcoversheetform',
	url : 'workListController/updateBatchCoverSheetDetails',
	region : 'center',
	header : false,
	permissionType : 'BatchCoverSheet',
	reference : 'batchCoverSheetForm'
	}]
});