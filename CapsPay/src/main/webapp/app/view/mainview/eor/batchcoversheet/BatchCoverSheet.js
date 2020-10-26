/**
 * Main WorkList - batch cover sheet view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.batchcoversheet.BatchCoverSheet', {
	extend : 'Ext.container.Container',
	xtype : 'eor-batchcoversheet',
	title : 'Batch Cover Sheet',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.eor.batchcoversheet.BatchCoverSheetForm', 'CapsPay.view.mainview.eor.batchcoversheet.BatchCoverSheetController', 'CapsPay.view.mainview.eor.batchcoversheet.BatchCoverSheetModel'],
	controller : 'eor-batchcoversheet-viewctrl',
	viewModel : {
		type : 'eor-batchcoversheet-viewmodel'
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
			xtype : 'numberfield',
			fieldLabel : 'Batch #',
			reference : 'batchSearchField',
			minValue : 0,
			hideTrigger : true,
			keyNavEnabled : false,
			mouseWheelEnabled : false,
			name : 'batchSearchField',
			listeners : {
				specialkey : 'onEnterClick'
			}
		}, {
			xtype : 'button',
			text : 'Search',
			margin : '0 0 0 10',
			reference : 'batchCoverSheetSearchBtn',
			handler : 'onSearchBtnClick'
		}, {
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
	xtype : 'eor-batchcoversheetform',
	url : 'workListController/updateBatchCoverSheetDetails',
	region : 'center',
	header : false,
	permissionType : 'BatchCoverSheet',
	reference : 'batchCoverSheetForm'
	}]
});