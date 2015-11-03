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
					bodyPadding : '5 10 5 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					fieldDefaults :{
						labelSeparator : ''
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
						fieldLabel : 'Client Ot Premium Mult Id',
						hidden : true,
						name : 'clientOtPremiumMultiplierId'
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
						reference:'clientNameDispField'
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
					    reference : 'htgMultiplierField',
						name:'htgMultiplier'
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
					    reference : 'otPremiumMultiplierField',
						name:'otPremiumMultiplier'
					},
					{
						xtype : 'customnumberfield',
						fieldLabel : 'OT Premium Multiplier decimal e.g. 1.65',
						maxWidth : 350,
						maxLength:9,
						decimalPrecision:6,
						allowBlank : false,
						reference : 'otPremiumMultiplierDecimalField',
						name : 'otPremiumMultiplierDecimal'
					}, {
						xtype : 'container',
						layout : 'hbox',
						padding : '5 5 0 0',
						items : [ {
							xtype : 'displayfield',
							fieldLabel : 'Last updated By'
						}, {
							xtype : 'displayfield',
							name : 'updateUser'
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