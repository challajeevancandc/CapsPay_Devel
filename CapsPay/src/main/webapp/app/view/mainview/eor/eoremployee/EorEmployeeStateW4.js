/**
 * Main's eor - Eor Employee -> State W4 view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeStateW4', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
	xtype : 'eoremployee-statew4',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeestatew4Grid',
	formReference : 'eoremployeestatew4Form',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeStateW4Form',
		bodyPadding : 5,
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		items : [ {
			xtype : 'fieldcontainer',
			// anchor : '100%',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : ''
			},
			items : [ {
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'State',
				labelWidth : 80,
				valueField : 'abbreviation',
				displayField : 'abbreviation',
				queryMode : 'local',
				forceSelection : true,
				width : '40%',
				maxWidth : 400,
				margin : '0 0 0 10',
				bind : {
					store : '{stateW4ComboList}'
				},
				listConfig : {
					minWidth : 200
				},
				reference : 'stateW4Cmb',
				name : 'state',
				listeners:{
					select : 'onStateW4ComboSelect'
				}
			}, {
				xtype : 'button',
				text : 'Add / Update',
				margin : '0 0 0 10',
				handler : 'onAddUpdateBtnClick'// onSaveBtnClick
			}, {
				xtype : 'button',
				text : 'Delete / Clear',
				margin : '0 0 0 10',
				handler : 'onClearBtnClick'
			} ]
		},
		{
			xtype : 'fieldset',
			maxWidth : 700,
			title : 'State W4 Parameters',
			anchor : '100%',
			autoHeight : true,
			autoDestroy : true ,
			reference : 'fieldSetStateW4Param'
		}
		/*{
			xtype : 'fieldset',
			title : 'State W4 Parameters',
			reference : 'fieldSetStateW4Param',
//			hidden : true,
			margin : '0 0 0 90',
			collapsible : false,
			maxWidth : 600,
			width : '100%',
			layout:{
				type :'vbox',
				pack :'start',
				align :'stretch'
			}
		}*/]
	}

	]

});