/**
 * Client - Truck Loading Date form view .
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.truckloadingdates.TruckLoadingDateForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'client-truckloadingdateForm',
					bodyPadding : '5 10 5 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						labelWidth : 100,
						anchor : '100%',
						maxWidth : 700
					},
					items : [
					/* hidden field is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'IdClientVenueLoadDate',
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
						xtype : 'datefield',
						fieldLabel : 'Truck Load Date',
						maxWidth : 210,
						allowBlank : false,
						forceSelection : true,
						//value : new Date(),
						format : Helper.getDefaultDateFormat(),
						name : 'loadDate'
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