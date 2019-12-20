package hu.blackbelt.judo.script.codegen.generator.tests

import hu.blackbelt.judo.meta.script.util.builder.ScriptBuilders
import hu.blackbelt.judo.script.codegen.generator.Script2JavaGenerator
import org.junit.jupiter.api.Test
import hu.blackbelt.judo.meta.expression.variable.util.builder.VariableBuilders
import hu.blackbelt.judo.meta.expression.util.builder.ExpressionBuilders
import org.eclipse.emf.ecore.EObject
import hu.blackbelt.judo.meta.asm.support.AsmModelResourceSupport
import java.io.File
import org.eclipse.emf.common.util.URI
import org.eclipse.emf.ecore.resource.Resource
import hu.blackbelt.judo.meta.measure.support.MeasureModelResourceSupport
import hu.blackbelt.judo.meta.expression.support.ExpressionModelResourceSupport

class JclGeneratorTest {

    Resource asmResource
    
    Resource measureResource
    
    ExpressionModelResourceSupport expressionModelResourceSupport
    
//    AsmModelAdapter modelAdapter
//    
//    def void initResources(EObject model) {
//        try {
//            val asmModelResourceSupport = AsmModelResourceSupport.loadAsm(AsmModelResourceSupport.LoadArguments.asmLoadArgumentsBuilder()
//                    .file(new File("src/test/model/asm.model"))
//                    .uri(URI.createURI("urn:test.judo-meta-asm"))
//                    .build());
//            asmResource = asmModelResourceSupport.getResource();
//            if (model != null) {
//                asmResource.getContents().add(model);
//            }
//            val measureModelResourceSupport = MeasureModelResourceSupport.loadMeasure(MeasureModelResourceSupport.LoadArguments.measureLoadArgumentsBuilder()
//                    .file(new File("src/test/model/measure.model"))
//                    .uri(URI.createURI("urn:test.judo-meta-measure"))
//                    .build());
//            measureResource = measureModelResourceSupport.getResource();
//            expressionModelResourceSupport = ExpressionModelResourceSupport.expressionModelResourceSupportBuilder()
//                    .uri(URI.createURI("urn:test.judo-meta-expression"))
//                    .build();
//            modelAdapter = new AsmModelAdapter(asmModelResourceSupport.getResourceSet(), measureModelResourceSupport.getResourceSet());
//            expressionBuilder = new JqlExpressionBuilder<>(modelAdapter, expressionModelResourceSupport.getResource());
//            scriptBuilder = new JclScriptBuilder(expressionBuilder, new AsmScriptModelAdapter(modelAdapter));
//            jclParser = new JclParser();
//        } catch (Exception e) {
//            throw new RuntimeException(e);
//        }
//    }
//	
	
	@Test
	def void test() {
		var generator = new Script2JavaGenerator;
//		var statement = ScriptBuilders.newNewStatementBuilder().withName("OrderInfo").withNamespace("demo::types").build;
		val typeName = ExpressionBuilders.newTypeNameBuilder().withName("integer").withNamespace("model::types").build
		var statement = ScriptBuilders
			.newScriptDeclarationBuilder()
			.withVariable(
				VariableBuilders
					.newIntegerVariableBuilder().withName("i")
					.withTypeName(typeName).build
			).build
		var script = ScriptBuilders.newScriptBuilder().withBlocks(ScriptBuilders.newScriptBlockBuilder().withStatements(statement).build).build;
		print(generator.generate(script));
	}
	
}
