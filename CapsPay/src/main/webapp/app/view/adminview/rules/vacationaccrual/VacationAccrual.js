

Ext.define('CapsPay.view.adminview.rules.vacationaccrual.VacationAccrual', {
    extend : 'CapsPay.view.common.CustomForm',
    xtype : 'rules-vacationaccrual',
    title : 'Vacation Accrual',
    requires : ['CapsPay.view.common.CustomForm','CapsPay.view.adminview.rules.vacationaccrual.VacationAccrualController', 'CapsPay.view.adminview.rules.vacationaccrual.VacationAccuralModel'],
    controller : 'rules-vacationaccrual-viewctrl',
    viewModel : {
        type : 'rules-vacationaccrual-viewmodel'
    },
    bodyPadding : '15 0 5 10',
    reference : 'vacationAccrual',
    isDeleteBtn : true,
    autoScroll : true,
    layout : {
        type : 'anchor',

    },
    fieldDefaults : {
        labelSeparator : '',
        fieldSeparator : ''
    },
    items : [{
        xtype : 'numberfield',
        name : 'waitPeriod',
        hideTrigger : true,
        labelWidth : 40,
        width : 110,
        margin : '0 0 0 10',
        fieldLabel : 'Wait Period',
        reference : 'waitPeriod',
        flex : 1
    },{
        xtype : 'form',
        border : false,
        layout : {
            type : 'vbox',
            align : 'stretch'
        },
        items : [{
            xtype : 'form',
            border : false,
            width : 500,
            layout : 'hbox',
            margin : '0 0 0 55',
            reference : 'vacationAccuralForm',
            defaults : {
                labelSeparator : ''
            },
            layout : {
                type : 'column',
                pack : 'start'
            },
            items : [{
                margin : '0 0 0 10',
                width : 75,
                xtype : 'label',
                html : 'Duration',
                flex : 1
            }, {
                margin : '0 0 0 10',
                width : 75,
                xtype : 'label',
                html : 'Accrual Hours',
                flex : 1
            }, {
                margin : '0 0 0 10',
                width : 75,
                xtype : 'label',
                html : 'Max Accural Hours',
                flex : 1
            }]
        },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 10',
                reference : 'Band1Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 1',
                    labelWidth : 40,
                }, {
                    xtype : 'customnumberfield',
                    hidden : true,
                    name : 'vacationAccrualId'
                },{
                    width : 75,
                    xtype : 'numberfield',
                    hideTrigger : true,
                    name : 'band1Duration',
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    hideTrigger : true,
                    name : 'band1AccrualHours'
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band1MaxAccrualHours',
                    hideTrigger : true,
                    referene : 'band1MaxAccrualHours'
                } ]
            },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 10',
                reference : 'Band2Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 2',
                    labelWidth : 40,

                },  {
                    xtype : 'customnumberfield',
                    hidden : true,
                    name : 'vacationAccrualId'
                },{
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band2Duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'band2AccrualHours',
                    hideTrigger : true
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band2MaxAccrualHours',
                    referene : 'band2MaxAccrualHours',
                    hideTrigger : true
                }]
            },
            {
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 10',
                reference : 'Band3Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 3',
                    labelWidth : 40,

                }, {
                    xtype : 'customnumberfield',
                    hidden : true,
                    name : 'vacationAccrualId'
                }, {
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band3Duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'band3AccrualHours',
                    hideTrigger : true
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band3MaxAccrualHours',
                    referene : 'band3MaxAccrualHours',
                    hideTrigger : true
                }]
            },{
                xtype : 'form',
                border : false,
                layout : 'hbox',
                margin: '0 0 0 10',
                reference : 'Band4Form',
                defaults : {
                    labelSeparator : ''
                },
                items : [{
                    xtype : 'displayfield',
                    fieldLabel : 'Band 4',
                    labelWidth : 40,

                }, {
                    xtype : 'customnumberfield',
                    hidden : true,
                    name : 'vacationAccrualId'
                }, {
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band4Duration',
                    hideTrigger : true
                },  {
                    margin : '0 0 0 10',
                    width : 76,
                    xtype : 'numberfield',
                    name : 'band4AccrualHours',
                    hideTrigger : true
                }, {
                    margin : '0 0 0 10',
                    width : 75,
                    xtype : 'numberfield',
                    name : 'band4MaxAccrualHours',
                    referene : 'band4MaxAccrualHours',
                    hideTrigger : true
                }]
            }
        ]
    }]
});