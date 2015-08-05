/**
 * Client - Client Truck Loading Date form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotpremiummultipliers.ClientOtPremiumMultiplierForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'client-clientotpremiummultiplierForm',
					bodyPadding : '20 10 20 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						labelWidth : 250,
						anchor : '100%',
						maxWidth : 700
					},
					items : [
					/* hidden field is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'IdClientOt Premium Mult',
						hidden : true,
						name : 'id'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'UpdateCount',
						hidden : true,
						name : 'updateCount'
					},
					/* eof the hidden field */
					{
						xtype:'displayfield',
						fieldLabel:'',
						value:'',
						reference:'clientNameDspField'
					},
					{
						xtype :'numberfield',
						fieldLabel:'HTG Multiplier',
						maxLength:4,
						allowDecimals:false,
						minValue: 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger: true,
					    maxWidth : 300,
					    keyNavEnabled: false,
					    allowBlank:false,
					    mouseWheelEnabled: false,
						name:'htgMult'
					},
					{
						xtype :'numberfield',
						fieldLabel:'OT Premium Multiplier Label e.g. 165',
						maxLength:4,
						allowDecimals:false,
						minValue: 0, //prevents negative numbers
					    // Remove spinner buttons, and arrow key and mouse wheel listeners
					    hideTrigger: true,
					    maxWidth : 300,
					    keyNavEnabled: false,
					    mouseWheelEnabled: false,
					    allowBlank:false,
						name:'otPremiumMult'
					},
					{
						xtype : 'customnumberfield',
						fieldLabel : 'OT Premium Multiplier decimal e.g. 1.65',
						maxWidth : 350,
						maxLength:9,
						decimalPrecision:6,
						allowBlank : false,
						name : 'otPremiumMultDecimal'
					}, {
						xtype : 'container',
						layout : 'hbox',
						padding : '5 5 0 0',
						items : [ {
							xtype : 'displayfield',
							fieldLabel : 'Last updated By'
						}, {
							xtype : 'tbspacer',
							width : 5
						}, {
							xtype : 'displayfield',
							name : 'updateUser'
						}, {
							xtype : 'tbspacer',
							width : 50
						}, {
							xtype : 'label',
							text : ' @ '
						}, {
							xtype : 'tbspacer',
							width : 5
						}, {
							xtype : 'displayfield',
							fieldLabel : '',
							name : 'updateDatetime'
						} ]
					} ]

				});