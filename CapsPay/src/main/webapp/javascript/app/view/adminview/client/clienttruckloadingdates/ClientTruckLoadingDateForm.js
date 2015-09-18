/**
 * Client - Client Truck Loading Date form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clienttruckloadingdates.ClientTruckLoadingDateForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'client-clienttruckloadingdateForm',
					bodyPadding : '5 10 5 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					fieldDefaults :{
						labelWidth : 120,
						anchor : '100%',
						labelSeparator : ''
					},
					defaults : {
						
						maxWidth : 700
					},
					items : [
					/* hidden field is used to save the form */
					{
						xtype : 'customtextfield',
						fieldLabel : 'ClientVenueLoadDate Id',
						hidden : true,
						name : 'clientTruckLoadingDateId'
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
						maxWidth : 230,
						allowBlank : false,
						forceSelection : true,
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