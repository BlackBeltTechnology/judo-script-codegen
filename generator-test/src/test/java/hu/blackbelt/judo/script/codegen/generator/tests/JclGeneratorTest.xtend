package hu.blackbelt.judo.script.codegen.generator.tests

import hu.blackbelt.judo.meta.expression.util.builder.ExpressionBuilders
import hu.blackbelt.judo.meta.expression.variable.util.builder.VariableBuilders
import hu.blackbelt.judo.meta.script.binding.util.builder.BindingBuilders
import hu.blackbelt.judo.meta.script.util.builder.ScriptBuilders
import hu.blackbelt.judo.script.codegen.generator.Script2JavaGenerator
import org.junit.jupiter.api.Test

class JclGeneratorTest {


	@Test
	def void test() {
		var generator = new Script2JavaGenerator;
		val typeName = ExpressionBuilders.newTypeNameBuilder().withName("integer").withNamespace("model::types").build
		var statement = ScriptBuilders
			.newScriptDeclarationBuilder()
			.withVariable(
				VariableBuilders
					.newIntegerVariableBuilder().withName("i")
					.withTypeName(typeName).build
			).build
		val script = ScriptBuilders.newScriptBuilder().withBlocks(ScriptBuilders.newScriptBlockBuilder().withStatements(statement).build).build;
		val binding = BindingBuilders.newOperationBindingBuilder()
		.withTypeName(ExpressionBuilders.newTypeNameBuilder().withName("OrderInfo").withNamespace("demo::service"))
		.withOperationName("test").build();
		print(generator.generate(script, binding));
	}
	
}
