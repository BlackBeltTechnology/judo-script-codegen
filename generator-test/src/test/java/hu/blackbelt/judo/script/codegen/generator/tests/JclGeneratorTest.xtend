package hu.blackbelt.judo.script.codegen.generator.tests

import hu.blackbelt.judo.meta.asm.runtime.AsmModel
import hu.blackbelt.judo.meta.expression.adapters.asm.AsmModelAdapter
import hu.blackbelt.judo.meta.expression.builder.jql.JqlExpressionBuilder
import hu.blackbelt.judo.meta.expression.support.ExpressionModelResourceSupport
import hu.blackbelt.judo.meta.expression.util.builder.ExpressionBuilders
import hu.blackbelt.judo.meta.measure.runtime.MeasureModel
import hu.blackbelt.judo.meta.script.adapters.AsmScriptModelAdapter
import hu.blackbelt.judo.meta.script.binding.util.builder.BindingBuilders
import hu.blackbelt.judo.meta.script.builder.jcl.JclScriptBuilder
import hu.blackbelt.judo.script.codegen.generator.Script2JavaGenerator
import hu.blackbelt.judo.tatami.workflow.DefaultWorkflowSetupParameters
import hu.blackbelt.judo.tatami.workflow.PsmDefaultWorkflow
import hu.blackbelt.model.northwind.Demo
import java.util.Collections
import org.eclipse.emf.common.util.URI
import org.junit.jupiter.api.BeforeAll
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestInstance
import org.junit.jupiter.api.Disabled

@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class JclGeneratorTest {

    var JclScriptBuilder scriptBuilder;

    @BeforeAll
    def void startTests() throws Exception {
        val psmModel = new Demo().fullDemo
        val defaultWorkflow = new PsmDefaultWorkflow(
                DefaultWorkflowSetupParameters.addTransformerCalculatedUris(
                        DefaultWorkflowSetupParameters.defaultWorkflowSetupParameters())
                        .psmModel(psmModel)
                        .modelName("northwind")
                        .ignoreAsm2jaxrsapi(true)
                        .ignoreAsm2Openapi(true)
                        .ignoreAsm2sdk(true)
                        .ignoreAsm2Script(true)
                        .dialectList(Collections.singletonList("hsqldb")));
        defaultWorkflow.startDefaultWorkflow()   
        val asmModel = defaultWorkflow.getTransformationContext().getByClass(AsmModel).get();
        val measureModel = defaultWorkflow.getTransformationContext().getByClass(MeasureModel).get();
        val modelAdapter = new AsmModelAdapter(asmModel.getResourceSet(), measureModel.getResourceSet());
        val expressionModelResourceSupport = ExpressionModelResourceSupport.expressionModelResourceSupportBuilder()
                    .uri(URI.createURI("urn:test.judo-meta-expression"))
                    .build();
        val expressionBuilder = new JqlExpressionBuilder(modelAdapter, expressionModelResourceSupport.getResource());
        scriptBuilder = new JclScriptBuilder(expressionBuilder, new AsmScriptModelAdapter(modelAdapter));
                                             
    }
    
    def void generate(CharSequence body) {
        var generator = new Script2JavaGenerator;
        val typeName = ExpressionBuilders.newTypeNameBuilder().withName("OrderInfo").withNamespace("demo::services").
            build;                
        val binding = BindingBuilders.newOperationBindingBuilder().withTypeName(typeName).
            withOperationName("changeShipment").build();
        val script = scriptBuilder.createScript(body.toString, typeName, "changeShipment")
        generator.generate(script, binding);
    }
    
    @Test
    def void testIntegerAssignment() {
        '''
        var demo::types::Integer i := 0
        var demo::types::Integer j := -10 + (1 + 3) * (4 - 2)
        var demo::types::Integer s := 'Test'!length()
        var demo::types::Integer c := s + 'A'!length() + j * 2
        '''.generate
    }
    
    @Test
    def void testStringAssignment() {
        '''
        var demo::types::String s := 'Test'
        var demo::types::String s2 := s + 'Test2'
        '''.generate
    }
    
    @Test
    def void testAttributeAssignment() {
        '''
           var demo::services::CategoryInfo category := new demo::services::CategoryInfo()
           var demo::services::CategoryInfo category2 := new demo::services::CategoryInfo(categoryName := 'categoryName2')
           category.categoryName := category2.categoryName
        '''.generate
    }
    
    @Test
    def void testConstruct() {
       '''
       new demo::services::CategoryInfo()
       new demo::services::CategoryInfo(categoryName := 'categoryName')
       var demo::services::CategoryInfo category := new demo::services::CategoryInfo()
       var demo::services::CategoryInfo category2 := new demo::services::CategoryInfo(categoryName := 'categoryName2')'''.generate
    }
    
    @Test
    def void testEmbeddedSingle() {
        '''
        var demo::services::OrderInfo oi := new demo::services::OrderInfo(
            comments := new demo::services::Comment(note := 'commentText')
        )
        '''.generate
    }
    
    @Test
    @Disabled
    def void testEmbeddedMulti() {
        '''
        var demo::services::OrderInfo oi := new demo::services::OrderInfo(
            comments := new demo::services::Comment[] {
                new demo::services::Comment(note := 'commentText1'),
                new demo::services::Comment(note := 'commentText2')
            }
        )
        '''.generate
    }
    
    @Test
    def void updateAttribute() {
        '''
            var demo::services::Comment comment := new demo::services::Comment(note := 'commentText')
            comment.note := 'commentText_modified'
        '''.generate
    }
    
    @Test
    def void updateRelationAttribute() {
        '''
            var demo::services::ProductInfo product := new demo::services::ProductInfo()
            product.category.categoryName := 'categoryName_modified'
            var demo::services::OrderItem orderItem := new demo::services::OrderItem();
            orderItem.product.category.categoryName := 'categoryName_modified2' 
        '''.generate
    }
    
    @Test
    def void testReferenceAddRemove() {
       '''
       var demo::services::CategoryInfo category := new demo::services::CategoryInfo()
       var demo::services::ProductInfo product := new demo::services::ProductInfo()
       product.category := category
       category.products += product
       category.products += new demo::services::ProductInfo()
       category.products -= product 
       return product
       '''.generate
    }
    
    @Test
    def void testReferenceNavigation() {
       '''
       var demo::services::CategoryInfo category := new demo::services::CategoryInfo()
       var demo::services::ProductInfo product := new demo::services::ProductInfo()
       product.category.products += category
       return product
       '''.generate
    }
    
    @Test
    def void testNavigationSet() {
       '''
       var demo::services::ProductInfo product := new demo::services::ProductInfo()
       var demo::services::OrderItem orderItem := new demo::services::OrderItem()
       orderItem.product := product
       var demo::services::CategoryInfo category := new demo::services::CategoryInfo()
       orderItem.product.category := category
       return product
       '''.generate
    }
    
    
    
    @Test
    def void testUnset() {
       '''
       var demo::services::CategoryInfo category := new demo::services::CategoryInfo()
       var demo::services::ProductInfo product := new demo::services::ProductInfo()
       product.category := category
       unset product.category
       '''.generate
   }
    
    @Test
    def void testDeleteInstance() {
       '''
       var demo::services::CategoryInfo category := new demo::services::CategoryInfo()
       delete category
       '''.generate
    }
    
    @Test
    def void test() {
        var body = '''
            var demo::types::Integer i
            var demo::services::CategoryInfo category := new demo::services::CategoryInfo(categoryName := "Laptop")
            var demo::services::ProductInfo product := 
                new demo::services::ProductInfo(
                    productName := 'Dell Vostro', 
                    unitPrice := 10000,
                    category := category
            )
        '''
        val typeName = ExpressionBuilders.newTypeNameBuilder().withName("OrderInfo").withNamespace("demo::services").
            build;        
        val script = scriptBuilder.createScript(body, typeName, "changeShipment")
        var generator = new Script2JavaGenerator;
        val binding = BindingBuilders.newOperationBindingBuilder().withTypeName(typeName).
            withOperationName("changeShipment").build();
        generator.generate(script, binding);
    }

}
