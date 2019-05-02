/**
 * Login Users window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.loginusers.LoginUsers', {
	extend : 'Ext.window.Window',
	requires : ['Ext.grid.Panel', 'Ext.window.Window', 'CapsPay.view.loginusers.LoginUsersController'],
	controller : 'loginusers-viewctrl',
	xtype : 'loginUsersWindow',
	gridReference : 'loginUsersGrid',
	modal : true,
	autoShow : true,
	width : 300,
	height : 300,
	layout : 'fit',
	closable : false,

	title : 'User Accounts',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'grid',
		reference : 'loginUsersGrid',
		itemId : 'loginUsersGridItemId',
		title : '',
		flex : 1,
		autoScroll : true,
		viewConfig : {
			// color of grid row
			getRowClass : function(record, rowIndex, rowParams, store) {
				return 'bw-grid-loginuser-cpg';
			}
		},
		columns : [{
			xtype : 'rownumberer',
			width : 40
		}, {
			text : 'User Id',
			dataIndex : 'userId',
			width : 100,
			flex : 1
		}],
		store : {
			model : 'CapsPay.model.security.User'
		},
		listeners : {
			itemclick : 'onGridRecordSelect'
		   // itemdblclick : 'onGridRecordSelect'
		}
	}],
	listeners: {
        beforehide: function( win, opts ) {
            return false;
        }
    }
});