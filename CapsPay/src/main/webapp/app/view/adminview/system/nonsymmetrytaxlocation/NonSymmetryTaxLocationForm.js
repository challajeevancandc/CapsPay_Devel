/**
 * This is NonSymTaxLocation form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytaxlocation.NonSymmetryTaxLocationForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'system-nonsymmetrytaxlocationform',
					isDuplicateBtn : false,
					autoScroll : true,
					bodyPadding : 10,
					defaults : {
						layout : 'anchor'
					},
					fieldDefaults : {
						labelSeparator : '',
						anchor : '100%',
						labelWidth : 130
					},
					items : [/* hidden field value is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'NonSymmetryTaxLocationId',
						name : 'nonSymmetryTaxLocationId',
						hidden : true
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount'
					},
					/* end */
					{
						xtype : 'fieldcontainer',
						// anchor : '100%',
						layout : {
							type : 'hbox',
							pack : 'start',
							align : 'stretch'
						},
						items : [ {
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Non-Symmetry Tax',
							valueField : 'nonSymmetryTaxId',
							displayField : 'taxTypeDescription',
							queryMode : 'local',
							bind : {
								store : '{nonSymmetryTaxComboList}'
							},
							allowBlank : false,
							maxWidth : 400,
							width : '70%',
							reference : 'nonSymmetryTaxCmb',
							name : 'nonSymmetryTaxId'
						}, {
							xtype : 'combo',
							selectOnFocus : true,
							fieldLabel : 'Location',
							allowBlank : false,
							bind : {
								store : '{locationCodeList}'
							},
							valueField : 'locationId',
							displayField : 'locationCode',
							queryMode : 'local',
							maxWidth : 200,
							labelWidth : 60,
							width : '30%',
							reference : 'locationCmb',
							name : 'locationId',
							margin : '0 0 0 15px'
						} ]
					}, {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Location Level',
						value : 0,
						bind : {
							store : '{locationLevelComboList}'
						},
						valueField : 'locationLevel',
						displayField : 'description',
						queryMode : 'local',
						maxWidth : 300,
						name : 'locationLevel'
					}, {
						xtype : 'container',
						layout : 'hbox',
						padding : '5 5 0 0',
						items : [ {
							xtype : 'displayfield',
							fieldLabel : 'Last updated By'
						}, {
							xtype : 'displayfield',
							name : 'userId'
						}, {
							xtype : 'displayfield',
							labelSeparator : '',
							margin : '0 0 0 10',
							labelWidth : 15,
							fieldLabel : ' @ '
						}, {
							xtype : 'displayfield',
							margin : '0 0 0 10',
							name : 'updateDatetime'
						} ]
					} ]
				});