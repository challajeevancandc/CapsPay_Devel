/**
 * Signatory Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.projects.ProjectSignatorySearchWindow', {
	extend : 'Ext.window.Window',
	requires : ['CapsPay.view.mainview.client.projects.ProjectSignatorySearchWindowController',
	 			'CapsPay.view.mainview.client.projects.ProjectSignatorySearchWindowModel' ],
	controller : 'client-projects-projectsignatorysearch-viewctrl',
	viewModel : {
		type : 'client-projects-projectsignatorysearch-viewmodel'
	},
	//parentViewController : null,
	xtype : 'projectSignatorySearchWindow',
	gridReference : 'projectSignatorySearchGrid',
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
		reference : 'projectSignatorySearchGrid',
		modelName : 'CapsPay.model.setup.SignatoryMaintenance',
		flex : 1,
		autoScroll : true,
		columns : [ {
			text : 'Signatory Name',
			dataIndex : 'signatoryName',
			flex : 1,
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
		} ],
		bind : {
			store : '{signatorySearchList}'
		},
		listeners : {
			itemdblclick : 'onGridRecordSelect'
		}
	}
	]
});