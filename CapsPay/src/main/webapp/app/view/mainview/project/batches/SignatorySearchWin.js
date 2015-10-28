/**
 * Signatory Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.SignatorySearchWin', {
	extend : 'Ext.window.Window',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Signatories',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'grid',
		flex : 1,
		autoScroll : true,
		columns : [ {
			text : 'Signatory Name',
			dataIndex : 'signatoryAccount',
			minWidth : 150
		}, {
			text : 'Signatory Number',
			dataIndex : 'signatoryNumber',
			flex : 1,
			minWidth : 200
		}, {
			text : 'City',
			dataIndex : 'city',
			flex : 1,
			minWidth : 100
		}, {
			text : 'State',
			dataIndex : 'state',
			flex : 1,
			minWidth : 100
		} ]
	/*
	 * , bind : { store : '{signatorySearchList}' }
	 */
	}

	]
});