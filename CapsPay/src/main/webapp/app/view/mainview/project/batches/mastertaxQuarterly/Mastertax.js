/**
 * Main WorkList - batch cover sheet view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.tax.mastertaxQuarterly.Mastertax', {
	extend : 'Ext.container.Container',
	xtype : 'tax-mastertaxQuarterly',
	title : 'Master Tax',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.tax.mastertaxQuarterly.MastertaxForm', 'CapsPay.view.mainview.tax.mastertaxQuarterly.MastertaxController', 'CapsPay.view.mainview.tax.mastertaxQuarterly.MastertaxModel'],
	controller : 'tax-mastertaxQuarterly-viewctrl',
	viewModel : {
		type : 'tax-mastertaxQuarterly-viewmodel'
	},
	// added property to get the grid object and form dynamically
	formReference : 'mastertaxForm',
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
				text : 'Load Data',
				margin : '0 0 0 10',
				reference : 'loadDataBtn',
				handler : 'onloadDataBtnClick'
			}, {
				xtype : 'button',
				text : 'Create RTS Files',
				margin : '0 0 0 10',
				reference : 'createRtsFileBtn',
				handler : 'oncreateRtsFileBtnClick'
			}]
		}],
		xtype : 'tax-mastertaxQuarterly-mastertaxForm',
		url : 'workListController/updateBatchCoverSheetDetails',
		region : 'center',
		header : false,
		reference : 'mastertaxForm'
	}]
});