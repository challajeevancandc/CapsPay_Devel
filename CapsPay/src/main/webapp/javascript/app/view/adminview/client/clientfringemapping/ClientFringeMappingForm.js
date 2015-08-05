/**
 * Client - Client Fringe Mapping form view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfringemapping.ClientFringeMappingForm',
				{
					extend : 'CapsPay.view.common.CustomForm',
					requires : [ 'CapsPay.view.common.CustomForm' ],
					xtype : 'client-clientfringemappingform',
					bodyPadding : '20 10 20 10',
					autoScroll : true,
					layout : {
						type : 'anchor',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						labelWidth : 120,
						anchor : '100%',
						maxWidth : 700
					},
					items : [
							/* hidden field is used to save the form */
							{
								xtype : 'customtextfield',
								fieldLabel : 'Idfr Fringe Mapping',
								hidden : true,
								name : 'id'
							},
							{
								xtype : 'customtextfield',
								fieldLabel : 'UpdateCount',
								hidden : true,
								name : 'updateCount'
							},
							/* eof the hidden field */
							{
								xtype : 'combo',
								fieldLabel : 'Fringe Line',
								bind : {
									store : '{fringeLineList}'
								},
								listConfig : {
									minWidth : 300
								},
								maxWidth : 400,
								allowBlank : false,
								forceSelection : true,
								valueField : 'idFringeLine',
								displayField : 'fringeName',
								queryMode : 'local',
								name : 'idFringeLine'
							},
							{
								xtype : 'combo',
								fieldLabel : 'Day Keys',
								bind : {
									store : '{dayKeyList}'
								},
								listConfig : {
									minWidth : 400
								},
								maxWidth : 400,
								allowBlank : false,
								forceSelection : true,
								valueField : 'dayKey',
								displayField : 'name',
								queryMode : 'local',
								name : 'dayKey',
								listeners : {
									select : 'onDayKeySelect'
								}
							},
							{
								xtype : 'displayfield',
								fieldLabel : 'Range',
								value : 'AICP#'
							},
							{
								xtype : 'customtextfield',
								fieldLabel : 'From',
								reference : 'fromAicpNumberField',
								maxLength : 20,
								labelStyle : 'margin-left:20px;',
								maxWidth : 250,
								name : 'fromAicpNumber'
							},
							{
								xtype : 'customtextfield',
								fieldLabel : 'To',
								reference : 'toAicpNumberField',
								maxLength : 20,
								labelStyle : 'margin-left:20px;',
								maxWidth : 250,
								name : 'toAicpNumber'
							},
							{
								xtype : 'combo',
								fieldLabel : 'MapType',
								bind : {
									store : '{mapTypeList}'
								},
								listConfig : {
									minWidth : 400
								},
								maxWidth : 400,
								allowBlank : false,
								forceSelection : true,
								valueField : 'mapType',
								displayField : 'name',
								queryMode : 'local',
								name : 'mapType',
								listeners : {
									select : 'onMapTypeSelect'
								}
							},
							{
								xtype : 'displayfield',
								fieldLabel : 'Blank',
								labelStyle : 'visibility:hidden;',
								maxWidth : 250,
								value : 'AICP#'
							},
							{
								xtype : 'customtextfield',
								fieldLabel : 'Value',
								maxLength : 20,
								maxWidth : 250,
								name : 'aicpNumber'
							},
							{
								xtype : 'displayfield',
								fieldLabel : 'Blank',
								labelStyle : 'visibility:hidden;',
								reference : 'maskInfoDspField',
								hidden : true,
								value : "# = copy char from day's costcode, $ = entire day's costcode, anything else is literal value"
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