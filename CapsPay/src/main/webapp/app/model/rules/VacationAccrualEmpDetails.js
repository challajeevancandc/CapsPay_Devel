Ext.define('CapsPay.model.rules.VacationAccrualEmpDetails', {
    extend: 'Ext.data.Model',
    fields: [{
        name: 'last4SSN',
        type: 'string'
    },{
        name: 'firstName',
        type: 'string'
    },{
        name: 'lastName',
        type: 'string'
    },{
        name: 'employeeType',
        type: 'string'
    },{
        name: 'hireDate',
        type: 'string'
    },{
        name:'vacationTaken',
        type:'float'
    },{
        name:'vacationAvailable',
        type:'float'
    },{
        name:'eligible',
        type:'string'
    },{
        name:'checkNumber',
        type:'string'
    },{
        name:'workedHours',
        type:'float'
    },{
        name:'vacationAccrued',
        type:'float'
    },{
        name: 'eorEmployeeId',
        type: 'int'
    },{
        name: 'isExcludeFromCalculation',
        type: 'string'
 /*   },{
        name: 'isFrontLoaded',
        type: 'string'
    },{
        name: 'frontLoadedHours',
        type: 'float'*/
    }]
});