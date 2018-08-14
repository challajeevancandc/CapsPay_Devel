/**
 * Vendor Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.timecard.fringe.FringeErrorWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.timecard.fringe.FringeErrorWindowController', 'CapsPay.view.timecard.fringe.FringeErrorWindowModel'],
	controller : 'timecard-fringe-fringeerror-viewctrl',
	viewModel : {
		type : 'timecard-fringe-fringeerror-viewmodel'
	},
	xtype : 'fringeErrorWindow',
	gridReference : 'fringeErrorGrid',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 600,
	height : 300,
	title : 'Fringe Errors/Warnings',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'grid',
		reference : 'fringeErrorGrid',
		modelName : 'CapsPay.model.timecard.FringeError',
		flex : 1,
		autoScroll : true,
		// title : 'Fringe Errors',
		columns : [{
			text : 'Message',
			dataIndex : 'computeMessage',
			flex : 1,
			minWidth : 150
		}],
		bind : {
			store : '{fringeErrorList}'
		}
	}

	]
});