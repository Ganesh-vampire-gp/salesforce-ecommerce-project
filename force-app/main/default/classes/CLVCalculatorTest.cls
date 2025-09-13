@isTest
public class CLVCalculatorTest {

    @testSetup
    static void setupTestData() {
        // Create test Account
        Account testAccount = new Account(Name='Test Account');
        insert testAccount;

        // Create test Contact
        Contact testContact = new Contact(LastName='Test Contact', AccountId=testAccount.Id);
        insert testContact;

        // Create a test Product
        Product2 testProduct = new Product2(
            Name = 'Test Product',
            IsActive = true
        );
        insert testProduct;

        // Create a test PricebookEntry
        PricebookEntry testPBE = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = testProduct.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        insert testPBE;

        // Create test Order (DRAFT status first)
        Order testOrder = new Order(
            AccountId = testAccount.Id,
            Status = 'Draft', // Start with Draft
            EffectiveDate = System.today(),
            Pricebook2Id = Test.getStandardPricebookId(),
            Contact__c = testContact.Id // Use your custom field's API name here
        );
        insert testOrder;

        // Create an OrderItem for the Order
        OrderItem testItem = new OrderItem(
            OrderId = testOrder.Id,
            PricebookEntryId = testPBE.Id,
            Quantity = 5, // This quantity * unit price (100) = 500 TotalAmount
            UnitPrice = 100.00
        );
        insert testItem;

        // Now activate the Order. This will let Salesforce calculate the TotalAmount.
        testOrder.Status = 'Activated';
        update testOrder;
    }

    @isTest
    static void testBatchExecution() {
        Test.startTest();
        CLVCalculator batch = new CLVCalculator();
        Database.executeBatch(batch);
        Test.stopTest();

        // Verify the results after batch execution
        Contact updatedContact = [SELECT Id, CLV_Score__c FROM Contact WHERE LastName = 'Test Contact'];
        // The TotalAmount should be 5 * 100 = 500
        System.assertEquals(500.00, updatedContact.CLV_Score__c, 'CLV Score should be 500.00');
    }
}