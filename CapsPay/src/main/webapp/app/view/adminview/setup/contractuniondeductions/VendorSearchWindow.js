/**
 * Vendor Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.adminview.setup.contractuniondeductions.VendorSearchWindow', {
	extend : 'Ext.window.Window',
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
			 * bind : { store : '{vendorSearchableFieldList}' },
			 */
			store : {
				fields : [ {
					name : 'id'
				}, {
					name : 'value'
				} ],
				data : [ {
					id : 'VendorNumber',
					value : 'Vendor Number'
				}, {
					id : 'VendorName',
					value : 'Vendor Name'
				} ]
			},
			value : 'VendorName',
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			reference : 'vendorSearchableFieldCmb'
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 150,
			reference : 'venderSearchTf'
		}, {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Submit'
		} ]
	}, {
		xtype : 'grid',
		flex : 1,
		autoScroll : true,
		// title : 'Vendor Search',
		columns : [ {
			text : 'ipdrVendor #',
			dataIndex : 'ipdrVendor',
			minWidth : 100,
			hidden : true
		}, {
			text : 'Vendor No',
			dataIndex : 'vendorNumber',
			flex : 1,
			minWidth : 80
		}, {
			text : 'Vendor Name',
			dataIndex : 'vendorName',
			flex : 1,
			minWidth : 200
		}, {
			text : 'Address',
			dataIndex : 'address',
			minWidth : 200,
			flex : 1
		}, {
			text : 'City',
			dataIndex : 'city',
			minWidth : 150
		}, {
			text : 'State',
			dataIndex : 'state',
			minWidth : 100
		} ],
		bind : {
			store : '{vendorList}'
		}
	}

	]
});