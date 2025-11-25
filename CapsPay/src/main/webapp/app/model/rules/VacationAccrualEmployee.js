Ext.define('CapsPay.model.rules.VacationAccrualEmployee', {
    extend: 'Ext.data.Model',
    fields: [{
        name: 'vacationAccrualEmployeeId',
        type: 'int'
    }, {
        name: 'clientId',
        type: 'int'
    },{
        name: 'eorEmployeeId',
        type: 'int'
    },{
        name: 'lastPaysheetId',
        type: 'float'
    },{
        name: 'hireDate',
        type: 'string'
    },{
       name: 'currentHours',
        type: 'float'
    }, {
        name: 'currentAccrued',
        type: 'float'
    },{
        name: 'currentTaken',
        type: 'int'
    },{
        name: 'isEligible',
        type: 'int'
    },{
        name: 'isDeleted',
        type: 'int'
    },{
        name: 'updatedBy',
        type: 'int'
    }, {
        name: 'previousBalance',
        type: 'float'
    },{
        name: 'isExcludeFromCalculation',
        type: 'int'
    },{
        name :'flatRate',
        type : 'float'
    },{
        name :'isPerPayPeriod',
        type : 'int'
    }]
});