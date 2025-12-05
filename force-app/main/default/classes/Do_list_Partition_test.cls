@isTest
public class Do_list_Partition_test {


    @isTest
    static void testCorrectPartions(){
        List<Integer> records = new List<Integer> {
            1, 2, 3, 4, 5,6,7,8,9,10,11
            };
        Test.startTest();
            List<List<Integer>> actual = (List<List<Integer>>) Do_list_Partition.doPartions(records,10, List<List<Integer>>.class);
        Test.stopTest();
        System.assertEquals(2, actual.size(), 'Incorrect number of partions');
        Integer tempNumber = 1;
        for(List<Integer> itemsActual :actual){
            for(Integer numb :itemsActual){
                System.assertEquals(tempNumber, numb, 'Order of elements isn\'t saved');
                ++tempNumber;
            }
        }
    }

}