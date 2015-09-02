/**
 * Tax Type Search window view
 * 
 * @author kamal
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytax.TaxTypeSearchWindow', {
	extend : 'Ext.window.Window',
	layout : 'border',
	modal : true,
	autoShow : true,
	width : 800,
	height : 500,
	title : 'Tax Type Search',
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
			 * bind : { store : '{costCodeSearchableFieldList}' },
			 */
			store : {
				fields : [ {
					name : 'id'
				}, {
					name : 'value'
				} ],
				data : [ {
					id : 'TaxType',
					value : 'Tax Type'
				}, {
					id : 'Description',
					value : 'Description'
				} ]
			},
			value : 'TaxType',
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			reference : 'taxTypeSearchableFieldCmb'
		}, {
			xtype : 'textfield',
			margin : '0 0 0 10',
			width : '30%',
			maxWidth : 150,
			reference : 'taxTypeSearchTf'
		}, {
			xtype : 'button',
			margin : '0 0 0 10',
			text : 'Submit'
		} ]
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		margin : 10,
		defaults : {
			labelSeparator : '',
			labelAlign : 'top',
			margin:'0 0 0 20',
		},
		items : [ {
			xtype : 'checkbox',
			margin:'0 0 0 0',
			fieldLabel : 'Federal Taxes'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'State',
			labelStyle:'visibility:hidden',
			valueField : 'state',
			displayField : 'name',
			queryMode : 'local',
			bind : {
				store : '{stateList}'
			},
			forceSelection : true,
			width : '30%',
			maxWidth : 150,
			reference : 'stateTaxFieldCmb'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'State Taxes'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Local Taxes'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Employer Taxes'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Exclude Billing'
		}, {
			xtype : 'checkbox',
			fieldLabel : 'Exclude EOR'
		} ]
	}, {
		xtype : 'grid',
		flex : 1,
		autoScroll : true,
		// title : 'Tax Type Search',
		columns : [ {
			text : 'Tax Type',
			dataIndex : 'taxType',
			minWidth : 150
		}, {
			text : 'Description',
			dataIndex : 'description',
			flex : 1,
			minWidth : 200
		} ]
	/*,
		bind : {
			store : '{taxTypeResultList}'
		}*/
	}

	]
});