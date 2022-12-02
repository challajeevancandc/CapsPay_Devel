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
				itemId : 'stateW4Combo',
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
			cls : 'custom-fieldset',
			anchor : '100%',
			autoHeight : true,
			autoDestroy : true,
			reference : 'fieldSetStateW4Param'
		}, {
			xtype : 'fieldset',
			title : 'Head Tax Opt Out',
			cls : 'custom-fieldset',
			maxWidth : 700,
			margin : '0 5 0 5',
			padding : '0 10',
			items : [{
				xtype : 'grid',
				reference : 'eorEmployeeHeadTaxOptOutGrid',
				modelName : 'CapsPay.model.eor.EorEmployeeHeadTaxOptOut',
				width : '100%',
				height : 100,
				border : true,
				autoScroll : true,
				columns : [{
					text : 'Head Tax',
					dataIndex : 'taxTypeDescription',
					minWidth : 150
				}, {
					text : 'Effective Date',
					dataIndex : 'effectiveDate',
					minWidth : 100
				}, {
					text : 'Notes',
					dataIndex : 'notes',
					flex : 1,
					minWidth : 350,
					cellWrap : true
				}],
				bind : {
					store : '{eorEmployeeHeadTaxOptOutList}'
				},
				flex : 1,
				split : true,
				listeners : {
					itemclick : 'onEorEmployeeHeadTaxOptOutSelection'
				}
			}, {
				xtype : 'form',
				border : false,
				reference : 'eorEmployeeHeadTaxOptOutForm',
				url : 'eorEmployeeController/saveOrUpdateEorEmployeeHeadTaxOptOut',
				items : [{
					xtype : 'fieldcontainer',
					margin : '10 0',
					layout : {
						type : 'hbox',
						pack : 'center'
					},
					items : [{
						xtype : 'button',
						text : 'Add / Update',
						reference : 'addEorEmployeeHeadTaxOptOut',
						handler : 'onAddUpdateEorEmployeeHeadTaxOptOutBtnClick'
					}, {
						xtype : 'button',
						text : 'Clear',
						margin : '0 0 0 10',
						reference : 'clearEorEmployeeHeadTaxOptOut',
						handler : 'onClearEorEmployeeHeadTaxOptOutBtnClick'
					}, {
						xtype : 'button',
						text : 'Delete',
						margin : '0 0 0 10',
						disabled : true,
						reference : 'deleteEorEmployeeHeadTaxOptOut',
						handler : 'onDeleteEorEmployeeHeadTaxOptOutBtnClick'
					}]
				}, {
					xtype : 'hiddenfield',
					fieldLabel : 'Eor Employee HeadTax Opt Out Id',
					name : 'eorEmployeeHeadTaxOptOutId',
					width : '80%'
				}, {
					xtype : 'hiddenfield',
					fieldLabel : 'Update Count',
					name : 'updateCount',
					width : '80%'
				}, {
					xtype : 'hiddenfield',
					fieldLabel : 'Effective Date',
					name : 'effectiveDate',
					width : '80%'
				}, {
					xtype : 'fieldcontainer',
//					margin : '10 0',
					layout : {
						type : 'hbox',
						pack : 'start'
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Head Tax',
						labelWidth : 80,
						valueField : 'nonSymmetryTaxId',
						displayField : 'taxTypeDescription',
						queryMode : 'local',
						forceSelection : true,
						width : '50%',
						maxWidth : 300,
						bind : {
							store : '{headTaxComboList}'
						},
						listConfig : {
							minWidth : 200
						},
						allowBlank : false,
						reference : 'headTaxCmb',
						name : 'nonSymmetryTaxId'
					}, {
						xtype : 'checkbox',
						margin : '0 0 0 10',
						labelWidth : 50,
						fieldLabel : 'Inactive',
						inputValue : 1,
						uncheckedValue : 0,
						reference : 'InActive',
						name : 'inActive'
					}]
				},	{
					xtype : 'customtextarea',
					fieldLabel : 'Notes',
					labelWidth : 80,
					minWidth : 300,
					maxWidth : 300,
					height : '20',
					name : 'notes'
				}, {
					xtype : 'container',
					layout : 'hbox',
					padding : 5,
					items : [{
						xtype : 'displayfield',
						fieldLabel : 'Updated Userid',
						name : 'userId'
					}, {
						xtype : 'tbspacer',
						width : 90
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Update Date',
						name : 'updateDatetime'
					}]
				}]
			}]
		}]
	}]
});