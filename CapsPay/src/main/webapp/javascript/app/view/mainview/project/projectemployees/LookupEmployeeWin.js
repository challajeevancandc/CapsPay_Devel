/**
 * Lookup Employee window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployees.LookupEmployeeWin', {
	extend : 'Ext.window.Window',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Employee Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		defaults : {
			labelSeparator : '',
			labelAlign : 'top',
			margin : '0 0 0 0',
		},
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'Last Name',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '35%',
			maxWidth : 200,
			name : 'lastName'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'First Name',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '35%',
			maxWidth : 200,
			name : 'firstName'
		}, {
			xtype : 'customtextfield',
			fieldLabel : 'SSN',
			labelWidth : 130,
			margin : '0 0 0 10',
			width : '25%',
			maxWidth : 100,
			name : 'ssn'
		}, {
			xtype : 'button',
			text : 'Search',
			margin : '25 10 0 10',
			listeners : {
				click : 'onSearchLookupBtnClick'
			}
		} ]
	}, {
		xtype : 'grid',
		flex : 1,
		autoScroll : true,
		title : 'Employee Search',
		columns : [ {
			text : 'UpdateCount',
			dataIndex : 'updateCount',
			minWidth : 150,
			hidden : true
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
			flex : 1,
			minWidth : 150
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Idemployee',
			dataIndex : 'idemployee',
			flex : 1,
			minWidth : 150
		}, {
			text : 'Wcomp-Type',
			dataIndex : 'wcompTypeCode',
			flex : 1,
			minWidth : 150
		} ]
	/*
	 * , bind : { store : '{taxTypeResultList}' }
	 */
	}

	]
});