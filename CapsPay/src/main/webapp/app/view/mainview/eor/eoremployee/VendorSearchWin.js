/**
 * Vendor Search window view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.VendorSearchWin', {
	extend : 'Ext.window.Window',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Agent Search',
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : 10,
		items : [ {
			xtype : 'combo',
			selectOnFocus : true,
			valueField : 'id',
			displayField : 'value',
			queryMode : 'local',
			/*
			 * bind : { store : '{vendorSearchList}' },
			 */
			store : {
				fields : [ {
					name : 'id'
				}, {
					name : 'value'
				} ],
				data : [ {
					id : 'amVendorNo',
					value : 'Vendor Number'
				}, {
					id : 'vendorName',
					value : 'Vendor Name'
				} ]
			},
			value : 'amVendorNo',
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			reference : 'vendorSearchableFieldCmb'
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 150,
			reference : 'vendorSearchTf'
		}, {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Submit'
		} ]
	}, {
		xtype : 'grid',
		flex : 1,
		autoScroll : true,
		 title : 'Vendor Search Results',
		 
		columns : [{
			xtype : 'rownumberer',
			minWidth : 30
		},
		           {
			text : 'ipdrVendor',
			dataIndex : 'ipdrVendor',
			minWidth : 150,
			hidden:true
		}, {
			text : 'Vendor No',
			dataIndex : 'amVendorNo',
			flex : 1,
			minWidth : 150
		},{
			text : 'Vendor Name',
			dataIndex : 'vendorName',
			flex : 1,
			minWidth : 150
		},{
			text : 'Address',
			dataIndex : 'address1',
			flex : 1,
			minWidth : 150
		},{
			text : 'City',
			dataIndex : 'city',
			flex : 1,
			minWidth : 150
		},{
			text : 'State',
			dataIndex : 'state',
			flex : 1,
			minWidth : 150
		} ]
	/*,
		bind : {
			store : '{vendorSearchList}'
		}*/
	}

	]
});