import 'package:swagger_dart_code_generator/src/code_generators/v2/swagger_models_generator_v2.dart';
import 'package:swagger_dart_code_generator/src/code_generators/v3/swagger_models_generator_v3.dart';
import 'package:swagger_dart_code_generator/src/models/generator_options.dart';
import 'package:swagger_dart_code_generator/src/swagger_models/responses/swagger_schema.dart';
import 'package:swagger_dart_code_generator/src/swagger_models/swagger_root.dart';
import 'package:test/test.dart';

import '../code_examples.dart';

void main() {
  final generator = SwaggerModelsGeneratorV3(
    GeneratorOptions(
      inputFolder: '',
      outputFolder: '',
    ),
  );
  final generator2 = SwaggerModelsGeneratorV2(
    GeneratorOptions(
      inputFolder: '',
      outputFolder: '',
    ),
  );

  final generator3 = SwaggerModelsGeneratorV2(
    GeneratorOptions(
      inputFolder: '',
      outputFolder: '',
      overrideEqualsAndHashcode: false,
    ),
  );

  group('generateDefaultValueFromMap', () {
    test('Should return default value', () {
      const defaultValue = 'true';
      const typeName = 'bool';
      const expectedResult = 'true';
      final result = generator.generateDefaultValueFromMap(
          DefaultValueMap(defaultValue: defaultValue, typeName: typeName));

      expect(result, contains(expectedResult));
    });

    test('Should return default from switch', () {
      const defaultValue = 'Animal';
      const typeName = 'Object';
      const expectedResult = 'Animal';
      final result = generator.generateDefaultValueFromMap(
          DefaultValueMap(defaultValue: defaultValue, typeName: typeName));

      expect(result, contains(expectedResult));
    });
  });

  group('getParameterTypeName', () {
    test('Should return validate parameter type name', () {
      const className = 'Animal';
      const parameterName = 'orderId';
      final parameter = SwaggerSchema(type: 'object');
      const expectedResult = 'Object';
      final result = generator.getParameterTypeName(
          className, parameterName, parameter, '', null);

      expect(result, contains(expectedResult));
    });

    test('Should return Object, because we dont jave map[items]', () {
      const className = 'Animal';
      const parameterName = 'orderId';
      final parameter = SwaggerSchema(type: 'array');
      const expectedResult = 'Object';
      final result = generator.getParameterTypeName(
          className, parameterName, parameter, '', null);

      expect(result, contains(expectedResult));
    });

    test('Should return Object, because we have map[oneOf]', () {
      const className = 'Animal';
      const parameterName = 'orderId';
      final parameter = SwaggerSchema(oneOf: [SwaggerSchema(type: 'animals')]);
      const expectedResult = 'Object';
      final result = generator.getParameterTypeName(
          className, parameterName, parameter, '', null);

      expect(result, contains(expectedResult));
    });

    test('Should return Object', () {
      const className = 'Animal';
      const parameterName = 'orderId';
      const expectedResult = 'Object';
      final result = generator.getParameterTypeName(
          className, parameterName, null, '', null);

      expect(result, contains(expectedResult));
    });

    test('Should return validate parameter type name', () {
      const className = 'Animal';
      const parameterName = 'orderId';
      final parameter = SwaggerSchema(ref: '#/definitions/Pet');
      const expectedResult = 'Pet';
      final result = generator.getParameterTypeName(
          className, parameterName, parameter, '', null);

      expect(result, contains(expectedResult));
    });

    test('Should return optional name parameter', () {
      const className = 'Animal';
      const parameterName = 'orderId';
      const refNameParameter = 'animals_Object';
      const expectedResult = 'AnimalsObject';
      final result = generator.getParameterTypeName(
          className, parameterName, null, '', refNameParameter);

      expect(result, contains(expectedResult));
    });

    test('Should return DateTime', () {
      const className = 'Animal';
      const parameterName = 'orderId';
      final parameter = SwaggerSchema(type: 'string', format: 'date-time');
      const expectedResult = 'DateTime';
      final result = generator.getParameterTypeName(
          className, parameterName, parameter, '', null);

      expect(result, contains(expectedResult));
    });

    test('Should return Uuid', () {
      final generator = SwaggerModelsGeneratorV2(
        GeneratorOptions(inputFolder: '', outputFolder: '', importPaths: [
          'package:uuid/uuid.dart',
        ], scalars: {
          'uuid': CustomScalar(type: 'Uuid', deserialize: 'parse')
        }),
      );
      const className = 'Person';
      const parameterName = 'id';
      final parameter = SwaggerSchema(type: 'string', format: 'uuid');
      const expectedResult = 'Uuid';
      final result = generator.getParameterTypeName(
          className, parameterName, parameter, '', null);

      expect(result, contains(expectedResult));
    });
  });

  group('generateFieldName', () {
    test('Should return validate field name', () {
      const name = 'Cat_Dog-Animals';
      const expectedResult = 'catDogAnimals';
      final result = generator.generateFieldName(name);

      expect(result, contains(expectedResult));
    });

    test('Should return \$forbiddenFieldName', () {
      const name = '#';
      const expectedResult = '\$forbiddenFieldName';
      final result = generator.generateFieldName(name);

      expect(result, contains(expectedResult));
    });

    test('Should return \$null', () {
      const name = 'null';
      const expectedResult = '\$null';
      final result = generator.generateFieldName(name);

      expect(result, contains(expectedResult));
    });

    test('Should return \$number', () {
      const name = '5element';
      const expectedResult = '\$5element';
      final result = generator.generateFieldName(name);

      expect(result, contains(expectedResult));
    });

    test('Should NOT return \$value', () {
      const name = 'value';
      const output = 'value';
      final result = generator.generateFieldName(name);
      expect(result, contains(output));
    });
  });

  group('generatePropertyContentByDefault', () {
    test('Should return property with JsonKey', () {
      final propertyEntryMap = SwaggerSchema(originalRef: 'Pet');
      const propertyName = 'shipDate';
      const jsonKeyExpendedResult = "@JsonKey(name: '$propertyName'";
      final result = generator.generatePropertyContentByDefault(
        prop: propertyEntryMap,
        propertyName: propertyName,
        propertyKey: propertyName,
        allEnumNames: [],
        allEnumListNames: [],
        requiredProperties: [],
        isDeprecated: false,
      );

      expect(result, contains(jsonKeyExpendedResult));
    });

    test('Should generate includeIfNull if option is true', () {
      final propertyEntryMap = SwaggerSchema(originalRef: 'Pet');
      const propertyName = 'shipDate';
      final result = SwaggerModelsGeneratorV3(GeneratorOptions(
        inputFolder: '',
        outputFolder: '',
        includeIfNull: false,
      )).generatePropertyContentByDefault(
        prop: propertyEntryMap,
        propertyName: propertyName,
        propertyKey: propertyName,
        allEnumNames: [],
        allEnumListNames: [],
        requiredProperties: [],
        isDeprecated: false,
      );

      expect(result, contains(', includeIfNull: false'));
    });

    test('Should generate includeIfNull: true for spec-nullable fields even when option is false', () {
      final propertyEntryMap = SwaggerSchema(originalRef: 'Pet', isNullable: true);
      const propertyName = 'shipDate';
      final result = SwaggerModelsGeneratorV3(GeneratorOptions(
        inputFolder: '',
        outputFolder: '',
        includeIfNull: false,
      )).generatePropertyContentByDefault(
        prop: propertyEntryMap,
        propertyName: propertyName,
        propertyKey: propertyName,
        allEnumNames: [],
        allEnumListNames: [],
        requiredProperties: [],
        isDeprecated: false,
      );

      expect(result, contains(', includeIfNull: true'));
    });

    test('Should NOT generate includeIfNull if option is false', () {
      final propertyEntryMap = SwaggerSchema(originalRef: 'Pet');
      const propertyName = 'shipDate';
      final result = generator.generatePropertyContentByDefault(
        prop: propertyEntryMap,
        propertyName: propertyName,
        propertyKey: propertyName,
        allEnumNames: [],
        allEnumListNames: [],
        requiredProperties: [],
        isDeprecated: false,
      );

      expect(result.contains(', includeIfNull: false'), equals(false));
    });
  });

  group('generateModelClassContent', () {
    test('Should return model class content', () {
      final map = SwaggerSchema.fromJson({});
      const className = 'Animals';
      const classExpectedResult = 'class Animals{';
      const factoryConstructorExpectedResult =
          '\tfactory Animals.fromJson(Map<String, dynamic> json) => _\$AnimalsFromJson(json);\n';
      final result = generator.generateModelClassContent(
        SwaggerRoot.empty,
        className,
        map,
        {},
        <DefaultValueMap>[],
        [],
        [],
        [],
        {},
        'fle_name',
      );

      expect(result, contains(classExpectedResult));
      expect(result, contains(factoryConstructorExpectedResult));
    });

    test('Should return model class content', () {
      final map = SwaggerSchema.fromJson({});
      const className = 'Animals';
      const classExpectedResult = 'class Animals{';
      const factoryConstructorExpectedResult =
          '\tfactory Animals.fromJson(Map<String, dynamic> json) => _\$AnimalsFromJson(json);\n';
      final result = generator2.generateModelClassContent(
        SwaggerRoot.empty,
        className,
        map,
        {},
        <DefaultValueMap>[],
        [],
        [],
        [],
        {},
        'fle_name',
      );

      expect(result, contains(classExpectedResult));
      expect(result, contains(factoryConstructorExpectedResult));
    });
  });

  group('generateConstructorPropertiesContent', () {
    test('Should return empty', () {
      const expectedResult = '';
      final result = generator.generateConstructorPropertiesContent(
        className: '',
        entityMap: {},
        defaultValues: [],
        requiredProperties: [],
        allEnumNames: [],
        allEnumListNames: [],
      );

      expect(result, contains(expectedResult));
    });

    test('Should return validate constructor property', () {
      final map = <String, SwaggerSchema>{'Animal': SwaggerSchema()};
      const expectedResult = 'this.animal';
      final result = generator.generateConstructorPropertiesContent(
        className: '',
        entityMap: map,
        defaultValues: [],
        requiredProperties: [],
        allEnumNames: [],
        allEnumListNames: [],
      );

      expect(result, contains(expectedResult));
    });
  });

  group('generatePropertyContentBySchema', () {
    test('Should return property content by schema', () {
      final map = SwaggerSchema(schema: SwaggerSchema(ref: 'Pet'));
      const propertyName = 'dog';
      const className = 'Animals';
      const propertyKey = 'Dog';
      const jsonKeyExpectedResult = "\t@JsonKey(name: 'Dog')\n";
      const fieldExpectedResult = '\tfinal Pet dog';
      final result = generator.generatePropertyContentBySchema(
        map,
        propertyName,
        propertyKey,
        className,
        [],
        [],
        {},
        [],
      );

      expect(result, contains(jsonKeyExpectedResult));
      expect(result, contains(fieldExpectedResult));
    });
  });

  group('generatePropertiesContent', () {
    test('Should return properties from ref', () {
      final map = {
        'Animals': SwaggerSchema(ref: '#/definitions/Pet'),
      };

      const className = 'Animals';
      const jsonKeyExpectedResult = "\t@JsonKey(name: 'Animals')\n";
      const fieldExpectedResult = 'final Pet? animals';
      final result = generator.generatePropertiesContent(
        SwaggerRoot.empty,
        map,
        {},
        className,
        <DefaultValueMap>[],
        [],
        [],
        [],
        [],
        {},
      );

      expect(result, contains(jsonKeyExpectedResult));
      expect(result, contains(fieldExpectedResult));
    });

    test('Should return properties from schema', () {
      final map = {
        'Animals': SwaggerSchema(
          schema: SwaggerSchema(ref: '#/definitions/Pet'),
        )
      };

      const className = 'Animals';
      const jsonKeyExpectedResult = "\t@JsonKey(name: 'Animals')\n";
      const fieldExpectedResult = 'final Pet animals';
      final result = generator.generatePropertiesContent(
        SwaggerRoot.empty,
        map,
        {},
        className,
        <DefaultValueMap>[],
        [],
        [],
        [],
        [],
        {},
      );

      expect(result, contains(jsonKeyExpectedResult));
      expect(result, contains(fieldExpectedResult));
    });

    test('Should return properties from default originalRef', () {
      final map = {
        'Animals': SwaggerSchema(originalRef: 'Pet'),
      };

      const className = 'Animals';
      const jsonKeyExpectedResult = "\t@JsonKey(name: 'Animals')\n";
      const fieldExpectedResult = 'final Pet animals';
      final result = generator.generatePropertiesContent(
        SwaggerRoot.empty,
        map,
        {},
        className,
        <DefaultValueMap>[],
        [],
        [],
        [],
        [],
        {},
      );

      expect(result, contains(jsonKeyExpectedResult));
      expect(result, contains(fieldExpectedResult));
    });

    test('Should return property \$with', () {
      final map = {
        'with': SwaggerSchema(originalRef: 'Pet'),
      };

      const className = 'Animals';
      const jsonKeyExpectedResult = "\t@JsonKey(name: 'with')\n";
      const fieldExpectedResult = 'final Pet \$with';
      final result = generator.generatePropertiesContent(
        SwaggerRoot.empty,
        map,
        {},
        className,
        <DefaultValueMap>[],
        [],
        [],
        [],
        [],
        {},
      );

      expect(result, contains(jsonKeyExpectedResult));
      expect(result, contains(fieldExpectedResult));
    });
  });

  group('generateListPropertyContent', () {
    test('Should return List<Object>', () {
      final map = SwaggerSchema(items: null);
      const propertyName = 'dog';
      const className = 'Animals';
      const propertyKey = 'Dog';
      const jsonKeyExpectedResult =
          "@JsonKey(name: 'Dog', defaultValue: <Object>[])";

      const propertyExpectedResult = 'final List<Object>? dog';
      final result = generator.generateListPropertyContent(
        propertyName: propertyName,
        propertyKey: propertyKey,
        className: className,
        prop: map,
        classesWithNullableLists: [],
        allEnumNames: [],
        allEnumListNames: [],
        basicTypesMap: {},
        requiredProperties: [],
        allClasses: {},
        isDeprecated: false,
      );

      expect(result, contains(jsonKeyExpectedResult));
      expect(result, contains(propertyExpectedResult));
    });

    test('Should add fromJson and toJson', () {
      final map = SwaggerSchema(items: SwaggerSchema(originalRef: 'Dog'));
      const propertyName = 'dog';
      const className = 'Animals';
      const propertyKey = 'Dog';
      final result = generator.generateListPropertyContent(
        propertyName: propertyName,
        propertyKey: propertyKey,
        className: className,
        prop: map,
        classesWithNullableLists: [],
        allEnumNames: ['Dog'],
        allEnumListNames: [],
        basicTypesMap: {},
        requiredProperties: [],
        allClasses: {},
        isDeprecated: false,
      );

      expect(
          result, contains('toJson: dogListToJson, fromJson: dogListFromJson'));
    });

    test('Should return List<Object>', () {
      final map =
          SwaggerSchema(items: SwaggerSchema(originalRef: 'TestOriginalRef'));
      const propertyName = 'dog';
      const className = 'Animals';
      const propertyKey = 'Dog';

      final result = generator.generateListPropertyContent(
        propertyName: propertyName,
        propertyKey: propertyKey,
        className: className,
        prop: map,
        classesWithNullableLists: [],
        allEnumNames: [],
        allEnumListNames: [],
        basicTypesMap: {},
        requiredProperties: [],
        allClasses: {},
        isDeprecated: false,
      );

      expect(result, contains('final List<TestOriginalRef>? dog;'));
    });

    test('Should return List<Object> by ref', () {
      final map =
          SwaggerSchema(items: SwaggerSchema(ref: '#/definitions/TestObject'));
      const propertyName = 'dog';
      const className = 'Animals';
      const propertyKey = 'Dog';

      final result = generator.generateListPropertyContent(
        propertyName: propertyName,
        propertyKey: propertyKey,
        className: className,
        prop: map,
        classesWithNullableLists: [],
        allEnumNames: [],
        allEnumListNames: [],
        basicTypesMap: {},
        requiredProperties: [],
        allClasses: {},
        isDeprecated: false,
      );

      expect(result, contains('final List<TestObject>? dog;'));
    });

    test(
        'Should return List<Object> when className ends with \$Item and items has nested object properties',
        () {
      final map = SwaggerSchema(
        items: SwaggerSchema(
          properties: {'name': SwaggerSchema(type: 'string')},
        ),
      );
      const propertyName = 'dog';
      const className = 'Animals\$Item';
      const propertyKey = 'Dog';

      final result = generator.generateListPropertyContent(
        propertyName: propertyName,
        propertyKey: propertyKey,
        className: className,
        prop: map,
        classesWithNullableLists: [],
        allEnumNames: [],
        allEnumListNames: [],
        basicTypesMap: {},
        requiredProperties: [],
        allClasses: {},
        isDeprecated: false,
      );

      expect(result, contains('final List<Object>? dog'));
    });

    test(
        'Should return List<enums.X> when className ends with \$Item and items is a string enum',
        () {
      final map = SwaggerSchema(
        items: SwaggerSchema(type: 'string', originalRef: 'Dog'),
      );
      const propertyName = 'dog';
      const className = 'Animals\$Item';
      const propertyKey = 'Dog';

      final result = generator.generateListPropertyContent(
        propertyName: propertyName,
        propertyKey: propertyKey,
        className: className,
        prop: map,
        classesWithNullableLists: [],
        allEnumNames: ['Dog'],
        allEnumListNames: [],
        basicTypesMap: {},
        requiredProperties: [],
        allClasses: {},
        isDeprecated: false,
      );

      expect(result, contains('final List<enums.Dog>? dog;'));
    });

    test(
        'Should return List<String> when className ends with \$Item and items is a plain string',
        () {
      final map = SwaggerSchema(items: SwaggerSchema(type: 'string'));
      const propertyName = 'dog';
      const className = 'Animals\$Item';
      const propertyKey = 'Dog';

      final result = generator.generateListPropertyContent(
        propertyName: propertyName,
        propertyKey: propertyKey,
        className: className,
        prop: map,
        classesWithNullableLists: [],
        allEnumNames: [],
        allEnumListNames: [],
        basicTypesMap: {},
        requiredProperties: [],
        allClasses: {},
        isDeprecated: false,
      );

      expect(result, contains('final List<String>? dog;'));
    });
  });

  group('generateEqualsOverride', () {
    test(
        "Should not return generated equals due to overrideEqualsAndHashcode set to false",
        () {
      const className = 'Animals';
      final result = generator3.generateEqualsOverride(
        "final String foo;",
        className,
        generator3.options,
      );

      expect(result, isEmpty);
    });

    test("Should not return generated equals due to empty properties", () {
      const className = 'Animals';
      final result = generator3.generateEqualsOverride(
        "",
        className,
        generator3.options,
      );

      expect(result, isEmpty);
    });

    test("Should not return generated equals due to non-formatted properties",
        () {
      const className = 'Animals';
      final result = generator3.generateEqualsOverride(
        "not_a_property",
        className,
        generator3.options,
      );

      expect(result, isEmpty);
    });

    test("Should return generated equals", () {
      const className = 'Animals';
      final expected = '''
@override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Animals &&
            (identical(other.foo, foo) ||
                const DeepCollectionEquality().equals(other.foo, foo))
    );
  }
    ''';
      final result = generator.generateEqualsOverride(
        "final String foo;",
        className,
        generator.options,
      );

      expect(result, expected);
    });
  });

  group('Tests for getValidatedClassName', () {
    test('Should', () {
      final result = generator.getValidatedClassName('Request');

      expect(result, equals('Request\$'));
    });
  });

  group('Tests for generateResponses', () {
    test('Should generate empty string for V2', () {
      final map = SwaggerRoot.parse(schemasResponsesWithResponse);
      final result = generator2.generate(
        root: map,
        fileName: 'fileName',
        allEnums: [],
      );

      expect(result, equals(''));
    });
  });

  group('Tests for models from responses', () {
    test('Should generate correct model from response', () {
      final map = SwaggerRoot.parse(requestWithReturnTypeInjected);
      final result = generator.generate(
        root: map,
        fileName: 'fileName',
        allEnums: [],
      );

      expect(result, contains('class ModelItemsGet\$Response'));
    });
  });

  group('Tests for additionalProperties', () {
    test('Should generate dynamic map type', () {
      final map = SwaggerRoot.parse(objectWithadditionalProperties);

      final result = generator.generate(
        root: map,
        fileName: 'fileName',
        allEnums: [],
      );

      expect(result, contains('final Map<String,dynamic>? metadata'));
    });
  });

  group('Tests for overridden format types', () {
    test('Should include deserialize function in JsonKey annotation', () {
      final map = SwaggerRoot.parse(schemasWithUuidsInProperties);
      final generator = SwaggerModelsGeneratorV3(
        GeneratorOptions(
          inputFolder: '',
          outputFolder: '',
          scalars: {
            'uuid': CustomScalar(
              type: 'Uuid',
              deserialize: 'Uuid.parse',
            ),
          },
        ),
      );

      final result = generator.generate(
        root: map,
        fileName: 'fileName',
        allEnums: [],
      );

      expect(
          result,
          contains(RegExp(
              r'''@_\$UuidJsonConverter\(\)\s*@JsonKey\(name: 'id'\)\s*final Uuid\? id;''')));
      expect(
          result,
          contains(RegExp(
              r'''@_\$UuidJsonConverter\(\)\s*@JsonKey\(name: 'list', defaultValue: <Uuid>\[\]\)\s*final List<Uuid>\? list;''')));
      expect(
          result,
          contains(
              'class _\$UuidJsonConverter implements json.JsonConverter<Uuid, dynamic>'));
      expect(result, contains('fromJson(json) => Uuid.parse(json);'));
      expect(result, contains('toJson(json) => json.toString();'));
    });

    test('Should include serialize/deserialize functions in JsonKey annotation',
        () {
      final map = SwaggerRoot.parse(schemasWithUuidsInProperties);
      final generator = SwaggerModelsGeneratorV3(
        GeneratorOptions(
          inputFolder: '',
          outputFolder: '',
          scalars: {
            'uuid': CustomScalar(
              type: 'Uuid',
              deserialize: 'customUuidParse',
              serialize: 'customUuidToString',
            ),
          },
        ),
      );

      final result = generator.generate(
        root: map,
        fileName: 'fileName',
        allEnums: [],
      );

      expect(
          result,
          contains(RegExp(
              r'''@_\$UuidJsonConverter\(\)\s*@JsonKey\(name: 'id'\)\s*final Uuid\? id;''')));
      expect(
          result,
          contains(
              'class _\$UuidJsonConverter implements json.JsonConverter<Uuid, dynamic>'));
      expect(result, contains('fromJson(json) => customUuidParse(json);'));
      expect(result, contains('toJson(json) => customUuidToString(json);'));
    });
  });
}
