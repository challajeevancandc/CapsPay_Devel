/**
 * Main's eor - Eor Employee -> State W4 view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeStateW4', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters'],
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
	items : [{
		xtype : 'form',
		border : false,
		reference : 'eorEmployeeStateW4Form',
		bodyPadding : 5,
		margin: 5,
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		items : [{
			xtype : 'fieldcontainer',
			// anchor : '100%',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'State',
				labelWidth : 80,
				valueField : 'abbreviation',
				displayField : 'state',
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
				listeners : {
					change : 'onStateW4ComboSelect'
				}
			}, {
				xtype : 'button',
				text : 'Add / Update',
				margin : '0 0 0 10',
				reference : 'addEorEmployeeW4State',
				handler : 'onEorEmployeeW4StateAdd'// onSaveBtnClick
			}, {
				xtype : 'button',
				text : 'Delete / Clear',
				margin : '0 0 0 10',
				reference : 'deleteEorEmployeeW4State',
				handler : 'onEorEmployeeW4StateDelete'
			}]
		}, {
			xtype : 'fieldset',
			maxWidth : 700,
			title : 'State W4 Parameters',
			cls : 'garnishmentTab',
			anchor : '100%',
			autoHeight : true,
			autoDestroy : true,
			reference : 'fieldSetStateW4Param'
		}]
	}

	]

});